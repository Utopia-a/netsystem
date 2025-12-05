package com.example.service;

import cn.hutool.core.text.CharSequenceUtil;
import com.example.entity.NetPackage;
import com.example.entity.OperationLog;
import com.example.entity.PackageSubscribeRequest;
import com.example.entity.User;
import com.example.entity.UserPackage;
import com.example.exception.CustomException;
import com.example.mapper.PackageMapper;
import com.example.mapper.OperationLogMapper;
import com.example.mapper.UserMapper;
import com.example.mapper.UserPackageMapper;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * 套餐管理业务
 */
@Service
public class PackageService {

    private static final String STATUS_UP = "UP";
    private static final String STATUS_DOWN = "DOWN";
    private static final String DEFAULT_SUBSCRIBE_STATUS = "ACTIVE";

    @Resource
    private PackageMapper packageMapper;
    @Resource
    private UserMapper userMapper;
    @Resource
    private UserPackageMapper userPackageMapper;
    @Resource
    private OperationLogMapper operationLogMapper;

    /**
     * 新增
     */
    public void add(NetPackage netPackage) {
        validatePackage(netPackage);
        fillDefaultPackageFields(netPackage);
        packageMapper.insert(netPackage);
        recordLog("PACKAGE_CREATE", "PACKAGE", "新增套餐：" + netPackage.getName(), "SUCCESS");
    }

    /**
     * 更新
     */
    public void update(NetPackage netPackage) {
        if (netPackage.getId() == null) {
            throw new CustomException("套餐ID不能为空");
        }
        validatePackage(netPackage);
        netPackage.setUpdateTime(LocalDateTime.now());
        packageMapper.updateById(netPackage);
        recordLog("PACKAGE_UPDATE", "PACKAGE", "更新套餐：" + netPackage.getName(), "SUCCESS");
    }

    /**
     * 删除
     */
    public void deleteById(Integer id) {
        packageMapper.deleteById(id);
        recordLog("PACKAGE_DELETE", "PACKAGE", "删除套餐ID：" + id, "SUCCESS");
    }

    /**
     * 查询所有
     */
    public List<NetPackage> selectAll(NetPackage params) {
        return packageMapper.selectAll(params);
    }

    /**
     * 分页查询
     */
    public PageInfo<NetPackage> selectPage(NetPackage params, Integer pageNum, Integer pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<NetPackage> list = packageMapper.selectAll(params);
        return PageInfo.of(list);
    }

    /**
     * 上下架
     */
    public void updateStatus(Integer id, String status) {
        if (!STATUS_UP.equals(status) && !STATUS_DOWN.equals(status)) {
            throw new CustomException("非法状态值");
        }
        int updated = packageMapper.updateStatus(id, status);
        if (updated == 0) {
            throw new CustomException("套餐不存在");
        }
        recordLog("PACKAGE_STATUS", "PACKAGE", "更新套餐状态，ID：" + id + "，状态：" + status, "SUCCESS");
    }

    /**
     * 手动订阅套餐
     */
    @Transactional(rollbackFor = Exception.class)
    public void subscribe(PackageSubscribeRequest request) {
        if (request.getUserId() == null || request.getPackageId() == null) {
            throw new CustomException("请选择用户和套餐");
        }
        NetPackage netPackage = packageMapper.selectById(request.getPackageId());
        if (netPackage == null) {
            throw new CustomException("套餐不存在");
        }
        if (STATUS_DOWN.equals(netPackage.getStatus())) {
            throw new CustomException("套餐已下架，无法订阅");
        }
        User user = userMapper.selectById(request.getUserId());
        if (user == null) {
            throw new CustomException("用户不存在");
        }
        UserPackage userPackage = new UserPackage();
        userPackage.setUserId(request.getUserId());
        userPackage.setPackageId(netPackage.getId());
        userPackage.setPackageName(netPackage.getName());
        userPackage.setBandwidth(netPackage.getBandwidth());
        userPackage.setTrafficLimit(netPackage.getTrafficLimit());
        userPackage.setPrice(defaultPrice(netPackage.getPrice()));
        userPackage.setStatus(CharSequenceUtil.isBlank(request.getStatus()) ? DEFAULT_SUBSCRIBE_STATUS : request.getStatus());
        userPackage.setStartTime(request.getStartTime() == null ? LocalDateTime.now() : request.getStartTime());
        userPackage.setExpireTime(request.getExpireTime());
        userPackage.setRemark(request.getRemark());
        userPackageMapper.insert(userPackage);
        recordLog("PACKAGE_SUBSCRIBE", "PACKAGE", "手动为用户 " + user.getUsername() + " 订阅套餐：" + netPackage.getName(), "SUCCESS");
    }

    private void validatePackage(NetPackage netPackage) {
        if (CharSequenceUtil.isBlank(netPackage.getName())) {
            throw new CustomException("套餐名称不能为空");
        }
        if (netPackage.getPrice() == null) {
            netPackage.setPrice(BigDecimal.ZERO);
        }
        if (CharSequenceUtil.isBlank(netPackage.getStatus())) {
            netPackage.setStatus(STATUS_UP);
        } else if (!STATUS_UP.equals(netPackage.getStatus()) && !STATUS_DOWN.equals(netPackage.getStatus())) {
            throw new CustomException("套餐状态非法");
        }
    }

    private void fillDefaultPackageFields(NetPackage netPackage) {
        LocalDateTime now = LocalDateTime.now();
        netPackage.setCreateTime(now);
        netPackage.setUpdateTime(now);
        if (netPackage.getStatus() == null) {
            netPackage.setStatus(STATUS_UP);
        }
    }

    private BigDecimal defaultPrice(BigDecimal price) {
        return price == null ? BigDecimal.ZERO : price;
    }

    private void recordLog(String action, String module, String detail, String result) {
        OperationLog log = new OperationLog();
        log.setRole("ADMIN");
        log.setAction(action);
        log.setModule(module);
        log.setDetail(detail);
        log.setResult(result);
        log.setIp(getClientIp());
        log.setCreateTime(LocalDateTime.now());
        operationLogMapper.insert(log);
    }

    private String getClientIp() {
        ServletRequestAttributes attributes = (ServletRequestAttributes) RequestContextHolder.getRequestAttributes();
        if (attributes == null) {
            return null;
        }
        HttpServletRequest request = attributes.getRequest();
        if (request == null) {
            return null;
        }
        String ip = request.getHeader("X-Forwarded-For");
        if (CharSequenceUtil.isNotBlank(ip)) {
            return ip.split(",")[0];
        }
        ip = request.getHeader("X-Real-IP");
        if (CharSequenceUtil.isNotBlank(ip)) {
            return ip;
        }
        return request.getRemoteAddr();
    }
}


