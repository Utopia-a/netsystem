package com.example.service;

import cn.hutool.core.collection.CollUtil;
import cn.hutool.core.text.CharSequenceUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.poi.excel.ExcelReader;
import cn.hutool.poi.excel.ExcelUtil;
import com.example.entity.Account;
import com.example.entity.DeviceBinding;
import com.example.entity.OperationLog;
import com.example.entity.PaymentRecord;
import com.example.entity.User;
import com.example.entity.UserDetailVO;
import com.example.entity.UserPackage;
import com.example.entity.UserStatusVO;
import com.example.exception.CustomException;
import com.example.mapper.OperationLogMapper;
import com.example.mapper.DeviceBindingMapper;
import com.example.mapper.PaymentRecordMapper;
import com.example.mapper.UserMapper;
import com.example.mapper.UserPackageMapper;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * 普通用户业务处理
 */
@Service
public class UserService {

    private static final String DEFAULT_PASSWORD = "123456";
    private static final String USER_ROLE = "USER";
    private static final DateTimeFormatter DATE_TIME_FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    @Resource
    private UserMapper userMapper;
    @Resource
    private DeviceBindingMapper deviceBindingMapper;
    @Resource
    private UserPackageMapper userPackageMapper;
    @Resource
    private PaymentRecordMapper paymentRecordMapper;
    @Resource
    private OperationLogMapper operationLogMapper;

    /**
     * 新增用户
     */
    public void add(User user) {
        validateUsernameUnique(user.getUsername(), null);
        fillDefaultFields(user);
        userMapper.insert(user);
        recordLog(user.getId(), "USER_CREATE", "ACCOUNT", "新增用户：" + user.getUsername(), "SUCCESS");
    }

    /**
     * 更新用户
     */
    public void updateById(User user) {
        validateUsernameUnique(user.getUsername(), user.getId());
        if (ObjectUtil.isNull(user.getStatus())) {
            user.setStatus(1);
        }
        user.setRole(USER_ROLE);
        userMapper.updateById(user);
        recordLog(user.getId(), "USER_UPDATE", "ACCOUNT", "更新用户信息：" + user.getUsername(), "SUCCESS");
    }

    /**
     * 用户端更新资料
     */
    public void updateProfile(User user) {
        userMapper.updateById(user);
        recordLog(user.getId(), "PROFILE_UPDATE", "ACCOUNT", "用户更新个人资料：" + user.getUsername(), "SUCCESS", "USER");
    }

    /**
     * 删除用户
     */
    public void deleteById(Integer id) {
        userMapper.deleteById(id);
        recordLog(id, "USER_DELETE", "ACCOUNT", "删除用户", "SUCCESS");
    }

    /**
     * 根据ID查询
     */
    public User selectById(Integer id) {
        return userMapper.selectById(id);
    }

    /**
     * 查询列表
     */
    public List<User> selectAll(User user) {
        List<User> list = userMapper.selectAll(user);
        maskSensitiveFields(list);
        return list;
    }

    /**
     * 用户登录
     */
    public Account login(Account account, String role) {
        User dbUser = userMapper.selectByUsername(account.getUsername());
        if (ObjectUtil.isNull(dbUser)) {
            throw new CustomException("用户不存在");
        }
        if (!account.getPassword().equals(dbUser.getPassword())) {
            throw new CustomException("账号或密码错误");
        }
        if (dbUser.getStatus() != null && dbUser.getStatus() == 0) {
            throw new CustomException("账号已禁用");
        }
        dbUser.setPassword(null);
        dbUser.setNewPassword(null);
        recordLog(dbUser.getId(), "LOGIN", "AUTH", "用户登录：" + dbUser.getUsername(), "SUCCESS", role);
        return dbUser;
    }

    /**
     * 用户注册
     */
    public void register(User user) {
        if (CharSequenceUtil.isBlank(user.getUsername()) || CharSequenceUtil.isBlank(user.getPassword())) {
            throw new CustomException("账号或密码不能为空");
        }
        validateUsernameUnique(user.getUsername(), null);
        if (CharSequenceUtil.isBlank(user.getName())) {
            user.setName(user.getUsername());
        }
        user.setRole(USER_ROLE);
        if (ObjectUtil.isNull(user.getStatus())) {
            user.setStatus(1);
        }
        user.setCreateTime(LocalDateTime.now());
        userMapper.insert(user);
    }

    /**
     * 分页查询
     */
    public PageInfo<User> selectPage(User user, Integer pageNum, Integer pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<User> list = userMapper.selectAll(user);
        maskSensitiveFields(list);
        return PageInfo.of(list);
    }

    /**
     * 重置密码
     */
    public void resetPassword(Integer id) {
        int updated = userMapper.resetPassword(id, DEFAULT_PASSWORD);
        if (updated == 0) {
            throw new CustomException("用户不存在");
        }
        recordLog(id, "PASSWORD_RESET", "ACCOUNT", "重置用户密码", "SUCCESS");
    }

    /**
     * 用户修改密码
     */
    public void updatePassword(Account account) {
        User db = userMapper.selectByUsername(account.getUsername());
        if (ObjectUtil.isNull(db)) {
            throw new CustomException("用户不存在");
        }
        if (!account.getPassword().equals(db.getPassword())) {
            throw new CustomException("原密码错误");
        }
        db.setPassword(account.getNewPassword());
        userMapper.updateById(db);
        recordLog(db.getId(), "PASSWORD_UPDATE", "AUTH", "用户修改密码：" + db.getUsername(), "SUCCESS", "USER");
    }

    /**
     * 更新状态
     */
    public void updateStatus(Integer id, Integer status) {
        int updated = userMapper.updateStatus(id, status);
        if (updated == 0) {
            throw new CustomException("用户不存在");
        }
        recordLog(id, "STATUS_UPDATE", "ACCOUNT", "更新用户状态为：" + status, "SUCCESS");
    }

    /**
     * 批量导入
     */
    @Transactional(rollbackFor = Exception.class)
    public int importUsers(MultipartFile file) {
        ExcelReader reader;
        try {
            reader = ExcelUtil.getReader(file.getInputStream());
        } catch (IOException e) {
            throw new CustomException("读取文件失败");
        }
        List<List<Object>> rows = reader.read(1);
        if (CollUtil.isEmpty(rows)) {
            throw new CustomException("导入数据为空");
        }
        List<User> users = new ArrayList<>();
        Set<String> usernames = new HashSet<>();
        for (List<Object> row : rows) {
            if (CollUtil.isEmpty(row)) {
                continue;
            }
            String username = getCellValue(row, 0);
            if (CharSequenceUtil.isBlank(username)) {
                continue;
            }
            if (!usernames.add(username)) {
                throw new CustomException("Excel中账号重复：" + username);
            }
            User user = new User();
            user.setUsername(username);
            user.setName(defaultIfBlank(getCellValue(row, 1), username));
            user.setPassword(defaultIfBlank(getCellValue(row, 2), DEFAULT_PASSWORD));
            user.setPhone(getCellValue(row, 3));
            user.setEmail(getCellValue(row, 4));
            user.setDorm(getCellValue(row, 5));
            user.setRole(USER_ROLE);
            user.setStatus(parseStatus(getCellValue(row, 6)));
            user.setCreateTime(parseDateTime(getCellValue(row, 7)));
            users.add(user);
        }
        if (CollUtil.isEmpty(users)) {
            throw new CustomException("导入数据为空");
        }
        // 检查数据库中是否已存在
        for (User user : users) {
            validateUsernameUnique(user.getUsername(), null);
            fillDefaultFields(user);
        }
        int count = userMapper.batchInsert(users);
        recordLog(null, "USER_IMPORT", "ACCOUNT", "批量导入用户，共 " + count + " 条", "SUCCESS");
        return count;
    }

    /**
     * 查询用户详情（包含设备、套餐、支付记录）
     */
    public UserDetailVO selectDetailById(Integer userId) {
        User user = userMapper.selectById(userId);
        if (ObjectUtil.isNull(user)) {
            throw new CustomException("用户不存在");
        }
        List<DeviceBinding> devices = deviceBindingMapper.selectByUserId(userId);
        List<UserPackage> packages = userPackageMapper.selectByUserId(userId);
        List<PaymentRecord> payments = paymentRecordMapper.selectByUserId(userId);
        user.setPassword(null);
        user.setNewPassword(null);
        UserDetailVO vo = new UserDetailVO();
        vo.setUser(user);
        vo.setDevices(devices);
        vo.setPackages(packages);
        vo.setPayments(payments);
        recordLog(userId, "USER_DETAIL_VIEW", "ACCOUNT", "查看用户详情：" + user.getUsername(), "SUCCESS");
        return vo;
    }

    /**
     * 个人中心状态：账号是否禁用、套餐到期时间
     */
    public UserStatusVO centerStatus(Integer userId) {
        User user = userMapper.selectById(userId);
        if (ObjectUtil.isNull(user)) {
            throw new CustomException("用户不存在");
        }
        LocalDateTime expire = null;
        List<UserPackage> list = userPackageMapper.selectByUserId(userId);
        for (UserPackage up : list) {
            if (up.getExpireTime() != null) {
                if (expire == null || up.getExpireTime().isAfter(expire)) {
                    expire = up.getExpireTime();
                }
            }
        }
        UserStatusVO vo = new UserStatusVO();
        vo.setDisabled(user.getStatus() != null && user.getStatus() == 0);
        vo.setExpireTime(expire);
        return vo;
    }

    private void validateUsernameUnique(String username, Integer id) {
        if (CharSequenceUtil.isBlank(username)) {
            throw new CustomException("账号不能为空");
        }
        User dbUser = userMapper.selectByUsername(username);
        if (dbUser != null && !dbUser.getId().equals(id)) {
            throw new CustomException("账号已存在");
        }
    }

    private void fillDefaultFields(User user) {
        if (CharSequenceUtil.isBlank(user.getPassword())) {
            user.setPassword(DEFAULT_PASSWORD);
        }
        if (CharSequenceUtil.isBlank(user.getName())) {
            user.setName(user.getUsername());
        }
        if (ObjectUtil.isNull(user.getStatus())) {
            user.setStatus(1);
        }
        user.setRole(USER_ROLE);
        if (ObjectUtil.isNull(user.getCreateTime())) {
            user.setCreateTime(LocalDateTime.now());
        }
    }

    private void maskSensitiveFields(List<User> users) {
        if (CollUtil.isEmpty(users)) {
            return;
        }
        users.forEach(user -> {
            user.setPassword(null);
            user.setNewPassword(null);
        });
    }

    private void recordLog(Integer userId, String action, String module, String detail, String result) {
        recordLog(userId, action, module, detail, result, "ADMIN");
    }

    private void recordLog(Integer userId, String action, String module, String detail, String result, String role) {
        OperationLog log = new OperationLog();
        log.setUserId(userId);
        log.setRole(role);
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

    private String getCellValue(List<Object> row, int index) {
        if (index >= row.size()) {
            return null;
        }
        Object cell = row.get(index);
        if (cell == null) {
            return null;
        }
        if (cell instanceof BigDecimal bigDecimal) {
            return bigDecimal.stripTrailingZeros().toPlainString();
        }
        return cell.toString().trim();
    }

    private String defaultIfBlank(String value, String defaultValue) {
        return CharSequenceUtil.isBlank(value) ? defaultValue : value;
    }

    private Integer parseStatus(String status) {
        if (CharSequenceUtil.isBlank(status)) {
            return 1;
        }
        if ("0".equals(status) || "禁用".equals(status) || "disabled".equalsIgnoreCase(status)) {
            return 0;
        }
        return 1;
    }

    private LocalDateTime parseDateTime(String value) {
        if (CharSequenceUtil.isBlank(value)) {
            return LocalDateTime.now();
        }
        try {
            return LocalDateTime.parse(value, DATE_TIME_FORMATTER);
        } catch (Exception e) {
            return LocalDateTime.now();
        }
    }
}


