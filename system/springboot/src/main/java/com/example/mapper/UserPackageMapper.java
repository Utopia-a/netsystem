package com.example.mapper;

import com.example.entity.UserPackage;

import java.util.List;

/**
 * 用户套餐订阅数据访问
 */
public interface UserPackageMapper {

    List<UserPackage> selectByUserId(Integer userId);

    int insert(UserPackage userPackage);
}


