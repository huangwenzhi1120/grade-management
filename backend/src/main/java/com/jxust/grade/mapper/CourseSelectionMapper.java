package com.jxust.grade.mapper;

import com.jxust.grade.entity.CourseSelection;
import org.apache.ibatis.annotations.*;

import java.util.List;

@Mapper
public interface CourseSelectionMapper {

    String BASE_COLUMNS = "SELECT cs.id, cs.student_id, cs.teaching_class_id, cs.select_time, cs.status, " +
            "s.student_no, s.name AS student_name, cl.class_name, m.major_name, " +
            "c.course_no, c.name AS course_name, c.credit, c.course_type, t.name AS teacher_name, " +
            "tc.semester, tc.schedule_info, tc.location, " +
            "sc.usual_score, sc.exam_score, sc.total_score, sc.grade_point, sc.status AS score_status " +
            "FROM course_selection cs " +
            "JOIN student s ON cs.student_id = s.id " +
            "JOIN clazz cl ON s.class_id = cl.id " +
            "JOIN major m ON s.major_id = m.id " +
            "JOIN teaching_class tc ON cs.teaching_class_id = tc.id " +
            "JOIN course c ON tc.course_id = c.id " +
            "JOIN teacher t ON tc.teacher_id = t.id " +
            "LEFT JOIN score sc ON sc.student_id = cs.student_id AND sc.teaching_class_id = cs.teaching_class_id ";

    @Select(BASE_COLUMNS + "WHERE cs.teaching_class_id = #{tcId} ORDER BY cs.id")
    List<CourseSelection> listByTeachingClass(Long tcId);

    @Select(BASE_COLUMNS + "WHERE cs.student_id = #{studentId} AND cs.teaching_class_id = #{tcId}")
    CourseSelection findByStudentAndTc(@Param("studentId") Long studentId, @Param("tcId") Long tcId);

    @Select(BASE_COLUMNS + "WHERE cs.id = #{id}")
    CourseSelection findById(Long id);

    @Select(BASE_COLUMNS +
            "WHERE cs.student_id = #{studentId} AND tc.semester = #{semester} AND c.course_no = #{courseNo} AND c.course_type = '选修'")
    List<CourseSelection> findElectiveSameCourse(@Param("studentId") Long studentId, @Param("semester") String semester, @Param("courseNo") String courseNo);

    @Select(BASE_COLUMNS + "WHERE cs.student_id = #{studentId} AND tc.semester = #{semester}")
    List<CourseSelection> listByStudentAndSemester(@Param("studentId") Long studentId, @Param("semester") String semester);

    @Select(BASE_COLUMNS + "WHERE cs.student_id = #{studentId} ORDER BY tc.semester DESC, cs.id")
    List<CourseSelection> listByStudent(Long studentId);

    @Select("<script>" + BASE_COLUMNS +
            "<where>" +
            "<if test='studentId != null'> AND cs.student_id = #{studentId} </if>" +
            "<if test='teachingClassId != null'> AND cs.teaching_class_id = #{teachingClassId} </if>" +
            "<if test='semester != null and semester != \"\"'> AND tc.semester = #{semester} </if>" +
            "<if test='keyword != null and keyword != \"\"'> AND (s.name LIKE CONCAT('%', #{keyword}, '%') OR s.student_no LIKE CONCAT('%', #{keyword}, '%') OR c.name LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "</where> ORDER BY cs.id DESC LIMIT #{size} OFFSET #{offset}" +
            "</script>")
    List<CourseSelection> findPage(@Param("studentId") Long studentId, @Param("teachingClassId") Long teachingClassId,
                                   @Param("semester") String semester, @Param("keyword") String keyword,
                                   @Param("offset") int offset, @Param("size") int size);

    @Select("<script>" +
            "SELECT COUNT(*) FROM course_selection cs JOIN student s ON cs.student_id = s.id " +
            "JOIN teaching_class tc ON cs.teaching_class_id = tc.id JOIN course c ON tc.course_id = c.id " +
            "<where>" +
            "<if test='studentId != null'> AND cs.student_id = #{studentId} </if>" +
            "<if test='teachingClassId != null'> AND cs.teaching_class_id = #{teachingClassId} </if>" +
            "<if test='semester != null and semester != \"\"'> AND tc.semester = #{semester} </if>" +
            "<if test='keyword != null and keyword != \"\"'> AND (s.name LIKE CONCAT('%', #{keyword}, '%') OR s.student_no LIKE CONCAT('%', #{keyword}, '%') OR c.name LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "</where></script>")
    long count(@Param("studentId") Long studentId, @Param("teachingClassId") Long teachingClassId,
               @Param("semester") String semester, @Param("keyword") String keyword);

    @Insert("INSERT INTO course_selection (student_id, teaching_class_id, select_time, status) VALUES (#{studentId}, #{teachingClassId}, #{selectTime}, 1)")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(CourseSelection selection);

    @Delete("DELETE FROM course_selection WHERE id = #{id}")
    int deleteById(Long id);

    @Select("SELECT COUNT(*) FROM course_selection WHERE teaching_class_id = #{tcId}")
    int countByTc(Long tcId);

    @Select("SELECT COUNT(*) FROM course_selection WHERE student_id = #{studentId}")
    int countByStudent(Long studentId);
}