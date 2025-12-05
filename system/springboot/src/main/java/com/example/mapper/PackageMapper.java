package com.example.mapper;

import com.example.entity.NetPackage;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

import java.util.List;

/**
 * 套餐数据访问
 */
public interface PackageMapper {

    int insert(NetPackage netPackage);

    int updateById(NetPackage netPackage);

    @Delete("delete from net_package where id = #{id}")
    int deleteById(Integer id);

    @Select("select * from net_package where id = #{id}")
    NetPackage selectById(Integer id);

    List<NetPackage> selectAll(NetPackage params);

    @Update("update net_package set status = #{status}, update_time = now() where id = #{id}")
    int updateStatus(@Param("id") Integer id, @Param("status") String status);
}


