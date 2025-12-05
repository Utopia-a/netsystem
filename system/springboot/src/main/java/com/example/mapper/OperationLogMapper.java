package com.example.mapper;

import com.example.entity.OperationLog;

import java.util.List;

/**
 * 操作日志数据访问
 */
public interface OperationLogMapper {

    int insert(OperationLog log);

    List<OperationLog> selectAll(OperationLog query);
}


