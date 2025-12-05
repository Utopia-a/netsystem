package com.example.mapper;

import com.example.entity.DeviceBinding;

import java.util.List;

/**
 * 用户设备绑定数据访问
 */
public interface DeviceBindingMapper {

    List<DeviceBinding> selectByUserId(Integer userId);

    int insert(DeviceBinding binding);

    int deleteById(Integer id);
}


