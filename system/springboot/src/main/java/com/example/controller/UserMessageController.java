package com.example.controller;

import com.example.common.Result;
import com.example.entity.UserMessage;
import com.example.service.UserMessageService;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/user/message")
public class UserMessageController {

    @Resource
    private UserMessageService userMessageService;

    @GetMapping("/list/{userId}")
    public Result list(@PathVariable Integer userId) {
        List<UserMessage> list = userMessageService.list(userId);
        return Result.success(list);
    }
}


