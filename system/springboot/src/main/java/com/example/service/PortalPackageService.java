package com.example.service;

import cn.hutool.core.text.CharSequenceUtil;
import com.example.entity.NetPackage;
import com.example.entity.OperationLog;
import com.example.entity.PackageOrderRequest;
import com.example.entity.PaymentRecord;
import com.example.entity.User;
import com.example.entity.UserPackage;
import com.example.exception.CustomException;
import com.example.mapper.OperationLogMapper;
import com.example.mapper.PackageMapper;
import com.example.mapper.PaymentRecordMapper;
import com.example.mapper.UserMapper;
import com.example.mapper.UserPackageMapper;
import com.example.service.UserMessageService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import jakarta.annotation.Resource;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.UUID;

/**
 * 用户端套餐与支付服务
 */
@Service
public class PortalPackageService {

    @Resource
    private PackageMapper packageMapper;
    @Resource
    private UserMapper userMapper;
    @Resource
    private UserPackageMapper userPackageMapper;
    @Resource
    private PaymentRecordMapper paymentRecordMapper;
    @Resource
    private OperationLogMapper operationLogMapper;
    @Resource
    private UserMessageService userMessageService;

    public List<NetPackage> availablePackages() {
        NetPackage params = new NetPackage();
        params.setStatus("UP");
        return packageMapper.selectAll(params);
    }

    public NetPackage detail(Integer id) {
        NetPackage netPackage = packageMapper.selectById(id);
        if (netPackage == null || !"UP".equals(netPackage.getStatus())) {
            throw new CustomException("套餐不存在或已下架");
        }
        return netPackage;
    }

    public List<UserPackage> subscriptions(Integer userId) {
        return userPackageMapper.selectByUserId(userId);
    }

    public List<PaymentRecord> paymentHistory(Integer userId) {
        return paymentRecordMapper.selectByUserId(userId);
    }

    @Transactional(rollbackFor = Exception.class)
    public void createOrder(PackageOrderRequest request) {
        if (request.getUserId() == null || request.getPackageId() == null) {
            throw new CustomException("请选择套餐");
        }
        NetPackage netPackage = detail(request.getPackageId());
        User user = userMapper.selectById(request.getUserId());
        if (user == null) {
            throw new CustomException("用户不存在");
        }
        String payType = CharSequenceUtil.isBlank(request.getPayType()) ? "WECHAT" : request.getPayType();
        LocalDateTime now = LocalDateTime.now();

        // 支付记录
        PaymentRecord record = new PaymentRecord();
        record.setUserId(user.getId());
        record.setOrderNo(generateOrderNo());
        record.setPackageName(netPackage.getName());
        record.setAmount(netPackage.getPrice() == null ? BigDecimal.ZERO : netPackage.getPrice());
        record.setPayType(payType);
        record.setStatus("PAID");
        record.setPayTime(now);
        paymentRecordMapper.insert(record);

        // 订阅记录（默认30天有效期，可根据业务调整）
        UserPackage userPackage = new UserPackage();
        userPackage.setUserId(user.getId());
        userPackage.setPackageId(netPackage.getId());
        userPackage.setPackageName(netPackage.getName());
        userPackage.setBandwidth(netPackage.getBandwidth());
        userPackage.setTrafficLimit(netPackage.getTrafficLimit());
        userPackage.setPrice(netPackage.getPrice());
        userPackage.setStatus("ACTIVE");
        userPackage.setStartTime(now);
        int validDays = netPackage.getValidDays() == null || netPackage.getValidDays() <= 0 ? 30 : netPackage.getValidDays();
        userPackage.setExpireTime(now.plusDays(validDays));
        userPackage.setRemark("在线下单支付");
        userPackageMapper.insert(userPackage);

        recordLog(user.getId(), "PACKAGE_ORDER", "PACKAGE",
                "用户订购套餐：" + netPackage.getName() + "，支付方式：" + payType, "SUCCESS");
        try {
            userMessageService.addMessage(user.getId(), "支付成功",
                    "您已成功订购套餐【" + netPackage.getName() + "】，有效期 " + validDays + " 天。", "PAY");
        } catch (Exception e) {
            // 消息通知失败不影响主流程
        }
    }

    private String generateOrderNo() {
        return DateTimeFormatter.ofPattern("yyyyMMddHHmmss").format(LocalDateTime.now())
                + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
    }

    private void recordLog(Integer userId, String action, String module, String detail, String result) {
        OperationLog log = new OperationLog();
        log.setUserId(userId);
        log.setRole("USER");
        log.setAction(action);
        log.setModule(module);
        log.setDetail(detail);
        log.setResult(result);
        log.setCreateTime(LocalDateTime.now());
        operationLogMapper.insert(log);
    }
}


