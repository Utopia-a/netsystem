package com.example.controller;

import com.example.common.Result;
import com.example.entity.Account;
import com.example.entity.User;
import com.example.entity.OperationLog;
import com.example.service.AdminService;
import com.example.service.UserService;
import com.example.service.OperationLogService;
import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.bind.annotation.*;

@RestController
public class WebController {

    @Resource
    private AdminService adminService;
    @Resource
    private OperationLogService operationLogService;
    @Resource
    private UserService userService;

    /**
     * 默认请求接口
     */
    @GetMapping("/")
    public Result hello() {
        return Result.success();
    }

    /**
     * 登录
     */
    @PostMapping("/login")
    public Result login(@RequestBody Account account, HttpServletRequest request) {
        Account ac = null;
        if ("ADMIN".equals(account.getRole())) {
            ac = adminService.login(account);
        } else if ("USER".equals(account.getRole())) {
            ac = userService.login(account, "USER");
        }
        if (ac != null) {
            OperationLog log = new OperationLog();
            log.setUserId(ac.getId());
            log.setRole(ac.getRole());
            log.setAction("LOGIN");
            log.setModule("AUTH");
            log.setDetail("账号登录：" + ac.getUsername());
            log.setResult("SUCCESS");
            log.setIp(getClientIp(request));
            operationLogService.record(log);
        }
        return Result.success(ac);
    }

    /**
     * 注册
     */
    @PostMapping("/register")
    public Result register(@RequestBody User user) {
        userService.register(user);
        return Result.success();
    }

    /**
     * 修改密码
     */
    @PutMapping("/updatePassword")
    public Result updatePassword(@RequestBody Account account, HttpServletRequest request) {
        if ("ADMIN".equals(account.getRole())) {
            adminService.updatePassword(account);
        }
        OperationLog log = new OperationLog();
        log.setUserId(account.getId());
        log.setRole(account.getRole());
        log.setAction("PASSWORD_UPDATE");
        log.setModule("AUTH");
        log.setDetail("修改密码：" + account.getUsername());
        log.setResult("SUCCESS");
        log.setIp(getClientIp(request));
        operationLogService.record(log);
        return Result.success();
    }

    private String getClientIp(HttpServletRequest request) {
        if (request == null) {
            return null;
        }
        String ip = request.getHeader("X-Forwarded-For");
        if (ip != null && !ip.isEmpty()) {
            return ip.split(",")[0];
        }
        ip = request.getHeader("X-Real-IP");
        if (ip != null && !ip.isEmpty()) {
            return ip;
        }
        return request.getRemoteAddr();
    }
}
