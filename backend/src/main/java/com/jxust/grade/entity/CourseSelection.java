package com.jxust.grade.entity;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class CourseSelection {
    private Long id;
    private Long studentId;
    private Long teachingClassId;
    private LocalDateTime selectTime;
    private Integer status;
    /** 关联展示字段 */
    private String studentNo;
    private String studentName;
    private String className;
    private String majorName;
    private String courseNo;
    private String courseName;
    private BigDecimal credit;
    private String courseType;
    private String teacherName;
    private String semester;
    private String scheduleInfo;
    private String location;
    private BigDecimal usualScore;
    private BigDecimal examScore;
    private BigDecimal totalScore;
    private BigDecimal gradePoint;
    /** 空表示未录入，1 暂存，2 已发布 */
    private Integer scoreStatus;
}