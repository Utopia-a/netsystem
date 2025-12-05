package com.example.service;

import com.example.entity.OperationLog;
import com.example.mapper.OperationLogMapper;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 操作日志服务
 */
@Service
public class OperationLogService {

    @Resource
    private OperationLogMapper operationLogMapper;

    /**
     * 记录日志
     */
    public void record(OperationLog log) {
        if (log.getCreateTime() == null) {
            log.setCreateTime(LocalDateTime.now());
        }
        operationLogMapper.insert(log);
    }

    /**
     * 查询列表
     */
    public List<OperationLog> selectAll(OperationLog query) {
        return operationLogMapper.selectAll(query);
    }

    /**
     * 分页查询
     */
    public PageInfo<OperationLog> selectPage(OperationLog query, Integer pageNum, Integer pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<OperationLog> list = operationLogMapper.selectAll(query);
        return PageInfo.of(list);
    }
}


