package com.example.mapper;

import com.example.entity.UserMessage;

import java.util.List;

public interface UserMessageMapper {

    int insert(UserMessage message);

    List<UserMessage> selectByUserId(Integer userId);
}


