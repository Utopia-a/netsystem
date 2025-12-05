package com.example.mapper;

import com.example.entity.PaymentRecord;

import java.util.List;

/**
 * 用户支付记录数据访问
 */
public interface PaymentRecordMapper {

    List<PaymentRecord> selectByUserId(Integer userId);

    int insert(PaymentRecord record);
}


