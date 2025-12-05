package com.example.mapper;

import com.example.entity.Notice;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Select;

import java.util.List;

/**
 * 公告数据访问
 */
public interface NoticeMapper {

    int insert(Notice notice);

    int updateById(Notice notice);

    @Delete("delete from notice where id = #{id}")
    int deleteById(Integer id);

    @Select("select * from notice where id = #{id}")
    Notice selectById(Integer id);

    List<Notice> selectAll(Notice notice);
}