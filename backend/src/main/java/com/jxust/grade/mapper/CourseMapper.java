package com.jxust.grade.mapper;

import com.jxust.grade.entity.Course;
import org.apache.ibatis.annotations.*;

import java.util.List;

@Mapper
public interface CourseMapper {

    @Select("<script>" +
            "SELECT * FROM course " +
            "<where>" +
            "<if test='keyword != null and keyword != \"\"'> AND (name LIKE CONCAT('%', #{keyword}, '%') OR course_no LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "<if test='courseType != null and courseType != \"\"'> AND course_type = #{courseType} </if>" +
            "</where> ORDER BY id LIMIT #{size} OFFSET #{offset}" +
            "</script>")
    List<Course> findPage(@Param("keyword") String keyword, @Param("courseType") String courseType,
                          @Param("offset") int offset, @Param("size") int size);

    @Select("<script>" +
            "SELECT COUNT(*) FROM course " +
            "<where>" +
            "<if test='keyword != null and keyword != \"\"'> AND (name LIKE CONCAT('%', #{keyword}, '%') OR course_no LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "<if test='courseType != null and courseType != \"\"'> AND course_type = #{courseType} </if>" +
            "</where></script>")
    long count(@Param("keyword") String keyword, @Param("courseType") String courseType);

    @Select("SELECT * FROM course ORDER BY id")
    List<Course> findAll();

    @Select("SELECT * FROM course WHERE id = #{id}")
    Course findById(Long id);

    @Insert("INSERT INTO course (course_no, name, credit, hours, course_type, department, description) " +
            "VALUES (#{courseNo}, #{name}, #{credit}, #{hours}, #{courseType}, #{department}, #{description})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(Course course);

    @Update("UPDATE course SET course_no = #{courseNo}, name = #{name}, credit = #{credit}, hours = #{hours}, " +
            "course_type = #{courseType}, department = #{department}, description = #{description} WHERE id = #{id}")
    int update(Course course);

    @Delete("DELETE FROM course WHERE id = #{id}")
    int deleteById(Long id);

    @Select("SELECT COUNT(*) FROM course WHERE course_no = #{no} AND id <> #{excludeId}")
    int countByNo(@Param("no") String no, @Param("excludeId") Long excludeId);
}