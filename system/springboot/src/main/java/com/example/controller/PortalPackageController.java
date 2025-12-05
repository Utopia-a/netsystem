package com.example.controller;

import com.example.common.Result;
import com.example.entity.NetPackage;
import com.example.entity.PackageOrderRequest;
import com.example.entity.PaymentRecord;
import com.example.entity.UserPackage;
import com.example.service.PortalPackageService;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 用户端套餐与缴费接口
 */
@RestController
@RequestMapping("/portal/package")
public class PortalPackageController {

    @Resource
    private PortalPackageService portalPackageService;

    /**
     * 可购买套餐列表
     */
    @GetMapping("/list")
    public Result list() {
        List<NetPackage> list = portalPackageService.availablePackages();
        return Result.success(list);
    }

    /**
     * 套餐详情
     */
    @GetMapping("/detail/{id}")
    public Result detail(@PathVariable Integer id) {
        NetPackage pkg = portalPackageService.detail(id);
        return Result.success(pkg);
    }

    /**
     * 下单订购
     */
    @PostMapping("/order")
    public Result order(@RequestBody PackageOrderRequest request) {
        portalPackageService.createOrder(request);
        return Result.success();
    }

    /**
     * 当前订阅
     */
    @GetMapping("/subscription/{userId}")
    public Result subscription(@PathVariable Integer userId) {
        List<UserPackage> list = portalPackageService.subscriptions(userId);
        return Result.success(list);
    }

    /**
     * 支付历史
     */
    @GetMapping("/paymentHistory/{userId}")
    public Result paymentHistory(@PathVariable Integer userId) {
        List<PaymentRecord> list = portalPackageService.paymentHistory(userId);
        return Result.success(list);
    }
}


