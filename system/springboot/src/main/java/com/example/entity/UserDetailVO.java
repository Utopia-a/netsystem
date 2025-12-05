package com.example.entity;

import java.util.List;

/**
 * 用户详情视图对象
 */
public class UserDetailVO {

    private User user;
    private List<DeviceBinding> devices;
    private List<UserPackage> packages;
    private List<PaymentRecord> payments;

    public User getUser() {
        return user;
    }

    public void setUser(User user) {
        this.user = user;
    }

    public List<DeviceBinding> getDevices() {
        return devices;
    }

    public void setDevices(List<DeviceBinding> devices) {
        this.devices = devices;
    }

    public List<UserPackage> getPackages() {
        return packages;
    }

    public void setPackages(List<UserPackage> packages) {
        this.packages = packages;
    }

    public List<PaymentRecord> getPayments() {
        return payments;
    }

    public void setPayments(List<PaymentRecord> payments) {
        this.payments = payments;
    }
}


