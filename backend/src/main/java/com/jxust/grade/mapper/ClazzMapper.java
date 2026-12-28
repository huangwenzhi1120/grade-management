package com.jxust.grade.mapper;

import com.jxust.grade.entity.Clazz;
import org.apache.ibatis.annotations.*;

import java.util.List;

@Mapper
public interface ClazzMapper {

    @Select("<script>" +
            "SELECT c.id, c.class_name, c.major_id, c.grade, c.counselor, m.major_name, " +
            "(SELECT COUNT(*) FROM student s WHERE s.class_id = c.id) AS student_count " +
            "FROM clazz c LEFT JOIN major m ON c.major_id = m.id " +
            "<where>" +
            "<if test='keyword != null and keyword != \"\"'> AND (c.class_name LIKE CONCAT('%', #{keyword}, '%') OR m.major_name LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "<if test='majorId != null'> AND c.major_id = #{majorId} </if>" +
            "</where> ORDER BY c.id LIMIT #{size} OFFSET #{offset}" +
            "</script>")
    List<Clazz> findPage(@Param("keyword") String keyword, @Param("majorId") Long majorId,
                         @Param("offset") int offset, @Param("size") int size);

    @Select("<script>" +
            "SELECT COUNT(*) FROM clazz c LEFT JOIN major m ON c.major_id = m.id " +
            "<where>" +
            "<if test='keyword != null and keyword != \"\"'> AND (c.class_name LIKE CONCAT('%', #{keyword}, '%') OR m.major_name LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "<if test='majorId != null'> AND c.major_id = #{majorId} </if>" +
            "</where></script>")
    long count(@Param("keyword") String keyword, @Param("majorId") Long majorId);

    @Select("SELECT c.id, c.class_name, c.major_id, c.grade, c.counselor, m.major_name " +
            "FROM clazz c LEFT JOIN major m ON c.major_id = m.id ORDER BY c.grade DESC, c.id")
    List<Clazz> findAll();

    @Select("SELECT * FROM clazz WHERE id = #{id}")
    Clazz findById(Long id);

    @Insert("INSERT INTO clazz (class_name, major_id, grade, counselor) VALUES (#{className}, #{majorId}, #{grade}, #{counselor})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(Clazz clazz);

    @Update("UPDATE clazz SET class_name = #{className}, major_id = #{majorId}, grade = #{grade}, counselor = #{counselor} WHERE id = #{id}")
    int update(Clazz clazz);

    @Delete("DELETE FROM clazz WHERE id = #{id}")
    int deleteById(Long id);

    @Select("SELECT COUNT(*) FROM clazz WHERE class_name = #{name} AND id <> #{excludeId}")
    int countByName(@Param("name") String name, @Param("excludeId") Long excludeId);

    @Select("SELECT COUNT(*) FROM student WHERE class_id = #{classId}")
    int countStudents(Long classId);

    @Select("SELECT COUNT(*) FROM clazz WHERE major_id = #{majorId}")
    int countByMajor(Long majorId);
}