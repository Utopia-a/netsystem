package com.example.service;

import com.example.entity.DeviceBinding;
import com.example.exception.CustomException;
import com.example.mapper.DeviceBindingMapper;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class DeviceBindingService {

    private static final int MAX_DEVICES = 5;

    @Resource
    private DeviceBindingMapper deviceBindingMapper;

    public List<DeviceBinding> selectByUserId(Integer userId) {
        return deviceBindingMapper.selectByUserId(userId);
    }

    public void bind(DeviceBinding binding) {
        List<DeviceBinding> list = deviceBindingMapper.selectByUserId(binding.getUserId());
        if (list != null && list.size() >= MAX_DEVICES) {
            throw new CustomException("最多绑定" + MAX_DEVICES + "台设备");
        }
        // 重复绑定校验（按 MAC）
        if (list != null) {
            for (DeviceBinding d : list) {
                if (d.getMacAddress() != null && d.getMacAddress().equalsIgnoreCase(binding.getMacAddress())) {
                    throw new CustomException("该设备已绑定");
                }
            }
        }
        binding.setStatus("ONLINE");
        binding.setBindTime(LocalDateTime.now());
        deviceBindingMapper.insert(binding);
    }

    public void unbind(Integer id) {
        deviceBindingMapper.deleteById(id);
    }
}


