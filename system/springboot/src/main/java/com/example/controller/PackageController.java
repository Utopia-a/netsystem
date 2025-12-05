package com.example.controller;

import com.example.common.Result;
import com.example.entity.NetPackage;
import com.example.entity.PackageSubscribeRequest;
import com.example.service.PackageService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 套餐与计费管理接口
 */
@RestController
@RequestMapping("/package")
public class PackageController {

    @Resource
    private PackageService packageService;

    /**
     * 新增
     */
    @PostMapping("/add")
    public Result add(@RequestBody NetPackage netPackage) {
        packageService.add(netPackage);
        return Result.success();
    }

    /**
     * 编辑
     */
    @PutMapping("/update")
    public Result update(@RequestBody NetPackage netPackage) {
        packageService.update(netPackage);
        return Result.success();
    }

    /**
     * 删除
     */
    @DeleteMapping("/delete/{id}")
    public Result delete(@PathVariable Integer id) {
        packageService.deleteById(id);
        return Result.success();
    }

    /**
     * 分页查询
     */
    @GetMapping("/selectPage")
    public Result selectPage(NetPackage params,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<NetPackage> page = packageService.selectPage(params, pageNum, pageSize);
        return Result.success(page);
    }

    /**
     * 查询全部
     */
    @GetMapping("/selectAll")
    public Result selectAll(NetPackage params) {
        List<NetPackage> list = packageService.selectAll(params);
        return Result.success(list);
    }

    /**
     * 上下架
     */
    @PutMapping("/updateStatus")
    public Result updateStatus(@RequestBody NetPackage netPackage) {
        packageService.updateStatus(netPackage.getId(), netPackage.getStatus());
        return Result.success();
    }

    /**
     * 手动订阅
     */
    @PostMapping("/subscribe")
    public Result subscribe(@RequestBody PackageSubscribeRequest request) {
        packageService.subscribe(request);
        return Result.success();
    }
}


