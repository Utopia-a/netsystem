package com.example.service;

import com.example.entity.UserMessage;
import com.example.mapper.UserMessageMapper;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class UserMessageService {

    @Resource
    private UserMessageMapper userMessageMapper;

    public void addMessage(Integer userId, String title, String content, String type) {
        UserMessage message = new UserMessage();
        message.setUserId(userId);
        message.setTitle(title);
        message.setContent(content);
        message.setType(type);
        message.setStatus("UNREAD");
        message.setCreateTime(LocalDateTime.now());
        userMessageMapper.insert(message);
    }

    public List<UserMessage> list(Integer userId) {
        return userMessageMapper.selectByUserId(userId);
    }
}


