package com.jxust.grade.mapper;

import com.jxust.grade.entity.Student;
import org.apache.ibatis.annotations.*;

import java.util.List;

@Mapper
public interface StudentMapper {

    @Select("<script>" +
            "SELECT s.*, m.major_name, c.class_name FROM student s " +
            "LEFT JOIN major m ON s.major_id = m.id LEFT JOIN clazz c ON s.class_id = c.id " +
            "<where>" +
            "<if test='keyword != null and keyword != \"\"'> AND (s.name LIKE CONCAT('%', #{keyword}, '%') OR s.student_no LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "<if test='majorId != null'> AND s.major_id = #{majorId} </if>" +
            "<if test='classId != null'> AND s.class_id = #{classId} </if>" +
            "</where> ORDER BY s.id LIMIT #{size} OFFSET #{offset}" +
            "</script>")
    List<Student> findPage(@Param("keyword") String keyword, @Param("majorId") Long majorId,
                           @Param("classId") Long classId, @Param("offset") int offset, @Param("size") int size);

    @Select("<script>" +
            "SELECT COUNT(*) FROM student s LEFT JOIN major m ON s.major_id = m.id LEFT JOIN clazz c ON s.class_id = c.id " +
            "<where>" +
            "<if test='keyword != null and keyword != \"\"'> AND (s.name LIKE CONCAT('%', #{keyword}, '%') OR s.student_no LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "<if test='majorId != null'> AND s.major_id = #{majorId} </if>" +
            "<if test='classId != null'> AND s.class_id = #{classId} </if>" +
            "</where></script>")
    long count(@Param("keyword") String keyword, @Param("majorId") Long majorId, @Param("classId") Long classId);

    @Select("SELECT s.*, m.major_name, c.class_name FROM student s " +
            "LEFT JOIN major m ON s.major_id = m.id LEFT JOIN clazz c ON s.class_id = c.id WHERE s.id = #{id}")
    Student findById(Long id);

    @Insert("INSERT INTO student (student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) " +
            "VALUES (#{studentNo}, #{name}, #{gender}, #{birthday}, #{majorId}, #{classId}, #{phone}, #{email}, #{enrollmentYear}, #{status})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(Student student);

    @Update("UPDATE student SET student_no = #{studentNo}, name = #{name}, gender = #{gender}, birthday = #{birthday}, " +
            "major_id = #{majorId}, class_id = #{classId}, phone = #{phone}, email = #{email}, enrollment_year = #{enrollmentYear}, status = #{status} WHERE id = #{id}")
    int update(Student student);

    @Delete("DELETE FROM student WHERE id = #{id}")
    int deleteById(Long id);

    @Select("SELECT COUNT(*) FROM student WHERE student_no = #{no} AND id <> #{excludeId}")
    int countByNo(@Param("no") String no, @Param("excludeId") Long excludeId);

    @Select("SELECT COUNT(*) FROM student WHERE class_id = #{classId}")
    int countByClass(Long classId);

    @Select("SELECT COUNT(*) FROM student WHERE major_id = #{majorId}")
    int countByMajor(Long majorId);

    @Select("SELECT m.major_name AS `name`, COUNT(s.id) AS `value` FROM major m " +
            "LEFT JOIN student s ON s.major_id = m.id GROUP BY m.id, m.major_name ORDER BY m.id")
    List<java.util.Map<String, Object>> countGroupByMajor();
}