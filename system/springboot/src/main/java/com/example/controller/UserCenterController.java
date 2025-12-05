package com.example.controller;

import com.example.common.Result;
import com.example.entity.Account;
import com.example.entity.DeviceBinding;
import com.example.entity.User;
import com.example.entity.UserDetailVO;
import com.example.service.DeviceBindingService;
import com.example.service.UserService;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 用户个人中心接口
 */
@RestController
@RequestMapping("/userCenter")
public class UserCenterController {

    @Resource
    private UserService userService;
    @Resource
    private DeviceBindingService deviceBindingService;

    /**
     * 获取个人资料
     */
    @GetMapping("/profile/{userId}")
    public Result profile(@PathVariable Integer userId) {
        User user = userService.selectById(userId);
        return Result.success(user);
    }

    /**
     * 更新个人资料（手机号、邮箱、宿舍）
     */
    @PutMapping("/profile/update")
    public Result updateProfile(@RequestBody User user) {
        userService.updateProfile(user);
        return Result.success();
    }

    /**
     * 修改密码（用户）
     */
    @PutMapping("/password")
    public Result updatePassword(@RequestBody Account account) {
        userService.updatePassword(account);
        return Result.success();
    }

    /**
     * 绑定设备
     */
    @PostMapping("/device/bind")
    public Result bind(@RequestBody DeviceBinding binding) {
        deviceBindingService.bind(binding);
        return Result.success();
    }

    /**
     * 解绑设备
     */
    @DeleteMapping("/device/unbind/{id}")
    public Result unbind(@PathVariable Integer id) {
        deviceBindingService.unbind(id);
        return Result.success();
    }

    /**
     * 查询我的设备
     */
    @GetMapping("/device/list/{userId}")
    public Result listDevices(@PathVariable Integer userId) {
        List<DeviceBinding> list = deviceBindingService.selectByUserId(userId);
        return Result.success(list);
    }

    /**
     * 账号状态与套餐到期时间
     */
    @GetMapping("/status/{userId}")
    public Result status(@PathVariable Integer userId) {
        return Result.success(userService.centerStatus(userId));
    }
}


