package com.jxust.grade.mapper;

import com.jxust.grade.entity.Teacher;
import org.apache.ibatis.annotations.*;

import java.util.List;

@Mapper
public interface TeacherMapper {

    @Select("<script>" +
            "SELECT * FROM teacher " +
            "<where>" +
            "<if test='keyword != null and keyword != \"\"'> AND (name LIKE CONCAT('%', #{keyword}, '%') OR teacher_no LIKE CONCAT('%', #{keyword}, '%') OR department LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "</where> ORDER BY id LIMIT #{size} OFFSET #{offset}" +
            "</script>")
    List<Teacher> findPage(@Param("keyword") String keyword, @Param("offset") int offset, @Param("size") int size);

    @Select("<script>" +
            "SELECT COUNT(*) FROM teacher " +
            "<where>" +
            "<if test='keyword != null and keyword != \"\"'> AND (name LIKE CONCAT('%', #{keyword}, '%') OR teacher_no LIKE CONCAT('%', #{keyword}, '%') OR department LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "</where></script>")
    long count(@Param("keyword") String keyword);

    @Select("SELECT * FROM teacher ORDER BY id")
    List<Teacher> findAll();

    @Select("SELECT * FROM teacher WHERE id = #{id}")
    Teacher findById(Long id);

    @Insert("INSERT INTO teacher (teacher_no, name, gender, title, department, phone, email) VALUES (#{teacherNo}, #{name}, #{gender}, #{title}, #{department}, #{phone}, #{email})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(Teacher teacher);

    @Update("UPDATE teacher SET teacher_no = #{teacherNo}, name = #{name}, gender = #{gender}, title = #{title}, department = #{department}, phone = #{phone}, email = #{email} WHERE id = #{id}")
    int update(Teacher teacher);

    @Delete("DELETE FROM teacher WHERE id = #{id}")
    int deleteById(Long id);

    @Select("SELECT COUNT(*) FROM teacher WHERE teacher_no = #{no} AND id <> #{excludeId}")
    int countByNo(@Param("no") String no, @Param("excludeId") Long excludeId);
}