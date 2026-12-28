package com.jxust.grade.mapper;

import com.jxust.grade.entity.Score;
import org.apache.ibatis.annotations.*;

import java.math.BigDecimal;
import java.util.List;

@Mapper
public interface ScoreMapper {

    String BASE_COLUMNS = "SELECT sc.id, sc.student_id, sc.teaching_class_id, sc.usual_score, sc.exam_score, sc.total_score, " +
            "sc.grade_point, sc.status, sc.created_at, sc.updated_at, " +
            "s.student_no, s.name AS student_name, cl.class_name, c.name AS course_name, c.course_no, c.credit, c.course_type, " +
            "t.name AS teacher_name, tc.semester " +
            "FROM score sc JOIN student s ON sc.student_id = s.id JOIN clazz cl ON s.class_id = cl.id " +
            "JOIN teaching_class tc ON sc.teaching_class_id = tc.id JOIN course c ON tc.course_id = c.id " +
            "JOIN teacher t ON tc.teacher_id = t.id ";

    @Select("SELECT * FROM score WHERE student_id = #{studentId} AND teaching_class_id = #{tcId}")
    Score findByStudentAndTc(@Param("studentId") Long studentId, @Param("tcId") Long tcId);

    @Insert("INSERT INTO score (student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) " +
            "VALUES (#{studentId}, #{teachingClassId}, #{usualScore}, #{examScore}, #{totalScore}, #{gradePoint}, #{status}, #{createdAt}, #{updatedAt})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(Score score);

    @Update("UPDATE score SET usual_score = #{usualScore}, exam_score = #{examScore}, total_score = #{totalScore}, " +
            "grade_point = #{gradePoint}, status = #{status}, updated_at = #{updatedAt} WHERE id = #{id}")
    int update(Score score);

    @Update("UPDATE score SET status = 2, updated_at = #{now} WHERE teaching_class_id = #{tcId} AND status = 1")
    int publishByTc(@Param("tcId") Long tcId, @Param("now") java.time.LocalDateTime now);

    @Update("UPDATE score SET status = 1, updated_at = #{now} WHERE teaching_class_id = #{tcId} AND status = 2")
    int revokeByTc(@Param("tcId") Long tcId, @Param("now") java.time.LocalDateTime now);

    @Delete("DELETE FROM score WHERE student_id = #{studentId} AND teaching_class_id = #{tcId}")
    int deleteByStudentAndTc(@Param("studentId") Long studentId, @Param("tcId") Long tcId);

    @Delete("DELETE FROM score WHERE teaching_class_id = #{tcId}")
    int deleteByTc(Long tcId);

    @Select(BASE_COLUMNS + "WHERE sc.student_id = #{studentId} AND sc.status = 2 ORDER BY tc.semester DESC, sc.id")
    List<Score> findPublishedByStudent(Long studentId);

    @Select(BASE_COLUMNS + "WHERE sc.student_id = #{studentId} ORDER BY tc.semester DESC, sc.id")
    List<Score> findAllByStudent(Long studentId);

    @Select("<script>" + BASE_COLUMNS +
            "<where>" +
            "<if test='teachingClassId != null'> AND sc.teaching_class_id = #{teachingClassId} </if>" +
            "<if test='teacherId != null'> AND tc.teacher_id = #{teacherId} </if>" +
            "<if test='semester != null and semester != \"\"'> AND tc.semester = #{semester} </if>" +
            "<if test='status != null'> AND sc.status = #{status} </if>" +
            "<if test='keyword != null and keyword != \"\"'> AND (s.name LIKE CONCAT('%', #{keyword}, '%') OR s.student_no LIKE CONCAT('%', #{keyword}, '%') OR c.name LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "</where> ORDER BY sc.updated_at DESC, sc.id DESC LIMIT #{size} OFFSET #{offset}" +
            "</script>")
    List<Score> findPage(@Param("teachingClassId") Long teachingClassId, @Param("teacherId") Long teacherId,
                         @Param("semester") String semester, @Param("status") Integer status, @Param("keyword") String keyword,
                         @Param("offset") int offset, @Param("size") int size);

    @Select("<script>" +
            "SELECT COUNT(*) FROM score sc JOIN student s ON sc.student_id = s.id " +
            "JOIN teaching_class tc ON sc.teaching_class_id = tc.id JOIN course c ON tc.course_id = c.id " +
            "<where>" +
            "<if test='teachingClassId != null'> AND sc.teaching_class_id = #{teachingClassId} </if>" +
            "<if test='teacherId != null'> AND tc.teacher_id = #{teacherId} </if>" +
            "<if test='semester != null and semester != \"\"'> AND tc.semester = #{semester} </if>" +
            "<if test='status != null'> AND sc.status = #{status} </if>" +
            "<if test='keyword != null and keyword != \"\"'> AND (s.name LIKE CONCAT('%', #{keyword}, '%') OR s.student_no LIKE CONCAT('%', #{keyword}, '%') OR c.name LIKE CONCAT('%', #{keyword}, '%')) </if>" +
            "</where></script>")
    long countPage(@Param("teachingClassId") Long teachingClassId, @Param("teacherId") Long teacherId,
                   @Param("semester") String semester, @Param("status") Integer status, @Param("keyword") String keyword);

    @Select("SELECT total_score FROM score WHERE teaching_class_id = #{tcId}")
    List<BigDecimal> findTotalsByTc(Long tcId);

    @Select("SELECT sc.total_score FROM score sc JOIN teaching_class tc ON sc.teaching_class_id = tc.id " +
            "WHERE sc.status = 2 AND tc.semester = #{semester}")
    List<BigDecimal> findPublishedTotalsBySemester(String semester);

    @Select("SELECT sc.total_score FROM score sc WHERE sc.status = 2")
    List<BigDecimal> findPublishedTotals();

    @Select("SELECT COUNT(*) FROM score WHERE teaching_class_id = #{tcId} AND status = 2")
    int countPublishedByTc(Long tcId);

    @Select("SELECT c.name AS `name`, ROUND(AVG(sc.total_score), 1) AS `avgScore`, COUNT(*) AS `cnt`, " +
            "ROUND(SUM(CASE WHEN sc.total_score >= 60 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS `passRate` " +
            "FROM score sc JOIN teaching_class tc ON sc.teaching_class_id = tc.id JOIN course c ON tc.course_id = c.id " +
            "WHERE sc.status = 2 GROUP BY c.id, c.name ORDER BY avgScore DESC")
    List<java.util.Map<String, Object>> courseAvgStats();
}