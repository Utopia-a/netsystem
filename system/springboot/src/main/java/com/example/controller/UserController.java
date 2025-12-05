package com.example.controller;

import com.example.common.Result;
import com.example.entity.User;
import com.example.entity.UserDetailVO;
import com.example.service.UserService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * 用户管理接口
 */
@RestController
@RequestMapping("/user")
public class UserController {

    @Resource
    private UserService userService;

    /**
     * 新增
     */
    @PostMapping("/add")
    public Result add(@RequestBody User user) {
        userService.add(user);
        return Result.success();
    }

    /**
     * 修改
     */
    @PutMapping("/update")
    public Result update(@RequestBody User user) {
        userService.updateById(user);
        return Result.success();
    }

    /**
     * 删除
     */
    @DeleteMapping("/delete/{id}")
    public Result delete(@PathVariable Integer id) {
        userService.deleteById(id);
        return Result.success();
    }

    /**
     * 查询所有
     */
    @GetMapping("/selectAll")
    public Result selectAll(User user) {
        List<User> list = userService.selectAll(user);
        return Result.success(list);
    }

    /**
     * 分页查询
     */
    @GetMapping("/selectPage")
    public Result selectPage(User user,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<User> page = userService.selectPage(user, pageNum, pageSize);
        return Result.success(page);
    }

    /**
     * 重置密码
     */
    @PutMapping("/resetPassword/{id}")
    public Result resetPassword(@PathVariable Integer id) {
        userService.resetPassword(id);
        return Result.success();
    }

    /**
     * 更新账号状态
     */
    @PutMapping("/updateStatus")
    public Result updateStatus(@RequestBody User user) {
        userService.updateStatus(user.getId(), user.getStatus());
        return Result.success();
    }

    /**
     * 批量导入
     */
    @PostMapping("/import")
    public Result importUsers(@RequestParam("file") MultipartFile file) {
        int count = userService.importUsers(file);
        return Result.success(count);
    }

    /**
     * 查看详情
     */
    @GetMapping("/detail/{id}")
    public Result detail(@PathVariable Integer id) {
        UserDetailVO detail = userService.selectDetailById(id);
        return Result.success(detail);
    }
}


