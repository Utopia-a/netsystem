package com.example.controller;

import com.example.common.Result;
import com.example.entity.OperationLog;
import com.example.service.OperationLogService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 操作日志接口
 */
@RestController
@RequestMapping("/operationLog")
public class OperationLogController {

    @Resource
    private OperationLogService operationLogService;

    /**
     * 分页查询
     */
    @GetMapping("/selectPage")
    public Result selectPage(OperationLog query,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<OperationLog> page = operationLogService.selectPage(query, pageNum, pageSize);
        return Result.success(page);
    }

    /**
     * 查询全部
     */
    @GetMapping("/selectAll")
    public Result selectAll(OperationLog query) {
        List<OperationLog> list = operationLogService.selectAll(query);
        return Result.success(list);
    }

    /**
     * 手动记录（预留，如需测试）
     */
    @PostMapping("/record")
    public Result record(@RequestBody OperationLog log) {
        operationLogService.record(log);
        return Result.success();
    }
}


