package com.jxust.grade.mapper;

import com.jxust.grade.entity.TeachingClass;
import org.apache.ibatis.annotations.*;

import java.util.List;

@Mapper
public interface TeachingClassMapper {

    String BASE_COLUMNS = "SELECT tc.id, tc.class_code, tc.course_id, tc.teacher_id, tc.semester, tc.capacity, " +
            "tc.schedule_info, tc.location, c.name AS course_name, c.course_no, c.credit, c.course_type, t.name AS teacher_name, " +
            "(SELECT COUNT(*) FROM course_selection cs WHERE cs.teaching_class_id = tc.id) AS selected_count, " +
            "(SELECT COUNT(*) FROM score sc WHERE sc.teaching_class_id = tc.id) AS scored_count " +
            "FROM teaching_class tc JOIN course c ON tc.course_id = c.id JOIN teacher t ON tc.teacher_id = t.id ";

    @Select("<script>" + BASE_COLUMNS +
            "<where>" +
            "<if test='keyword != null and keyword != \"\"'> AND (c.name LIKE CONCAT('%', #{keyword}, '%') OR tc.class_code LIKE CONCAT('%', #{keyword}, '%') OR t.name LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "<if test='semester != null and semester != \"\"'> AND tc.semester = #{semester} </if>" +
            "<if test='teacherId != null'> AND tc.teacher_id = #{teacherId} </if>" +
            "</where> ORDER BY tc.semester DESC, tc.id LIMIT #{size} OFFSET #{offset}" +
            "</script>")
    List<TeachingClass> findPage(@Param("keyword") String keyword, @Param("semester") String semester,
                                 @Param("teacherId") Long teacherId, @Param("offset") int offset, @Param("size") int size);

    @Select("<script>" +
            "SELECT COUNT(*) FROM teaching_class tc JOIN course c ON tc.course_id = c.id JOIN teacher t ON tc.teacher_id = t.id " +
            "<where>" +
            "<if test='keyword != null and keyword != \"\"'> AND (c.name LIKE CONCAT('%', #{keyword}, '%') OR tc.class_code LIKE CONCAT('%', #{keyword}, '%') OR t.name LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "<if test='semester != null and semester != \"\"'> AND tc.semester = #{semester} </if>" +
            "<if test='teacherId != null'> AND tc.teacher_id = #{teacherId} </if>" +
            "</where></script>")
    long count(@Param("keyword") String keyword, @Param("semester") String semester, @Param("teacherId") Long teacherId);

    @Select(BASE_COLUMNS + "WHERE tc.id = #{id}")
    TeachingClass findById(Long id);

    @Insert("INSERT INTO teaching_class (class_code, course_id, teacher_id, semester, capacity, schedule_info, location) " +
            "VALUES (#{classCode}, #{courseId}, #{teacherId}, #{semester}, #{capacity}, #{scheduleInfo}, #{location})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(TeachingClass tc);

    @Update("UPDATE teaching_class SET class_code = #{classCode}, course_id = #{courseId}, teacher_id = #{teacherId}, " +
            "semester = #{semester}, capacity = #{capacity}, schedule_info = #{scheduleInfo}, location = #{location} WHERE id = #{id}")
    int update(TeachingClass tc);

    @Delete("DELETE FROM teaching_class WHERE id = #{id}")
    int deleteById(Long id);

    @Select("SELECT DISTINCT semester FROM teaching_class ORDER BY semester DESC")
    List<String> findSemesters();

    @Select("SELECT COUNT(*) FROM teaching_class WHERE class_code = #{code} AND id <> #{excludeId}")
    int countByCode(@Param("code") String code, @Param("excludeId") Long excludeId);

    @Select("SELECT COUNT(*) FROM teaching_class WHERE course_id = #{courseId}")
    int countByCourse(Long courseId);

    @Select("SELECT COUNT(*) FROM teaching_class WHERE teacher_id = #{teacherId}")
    int countByTeacher(Long teacherId);

    @Select("SELECT COUNT(*) FROM course_selection WHERE teaching_class_id = #{tcId}")
    int countSelections(Long tcId);
}