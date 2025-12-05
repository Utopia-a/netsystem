package com.example.mapper;

import com.example.entity.User;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

import java.util.List;

/**
 * 用户数据访问
 */
public interface UserMapper {

    int insert(User user);

    int batchInsert(@Param("list") List<User> users);

    int updateById(User user);

    int deleteById(Integer id);

    User selectById(Integer id);

    List<User> selectAll(User user);

    @Select("select * from sys_user where username = #{username}")
    User selectByUsername(String username);

    @Update("update sys_user set password = #{password} where id = #{id}")
    int resetPassword(@Param("id") Integer id, @Param("password") String password);

    @Update("update sys_user set status = #{status} where id = #{id}")
    int updateStatus(@Param("id") Integer id, @Param("status") Integer status);
}


