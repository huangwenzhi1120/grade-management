package com.jxust.grade.entity;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class Score {
    private Long id;
    private Long studentId;
    private Long teachingClassId;
    private BigDecimal usualScore;
    private BigDecimal examScore;
    private BigDecimal totalScore;
    private BigDecimal gradePoint;
    private Integer status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    /** 关联展示字段 */
    private String studentNo;
    private String studentName;
    private String className;
    private String courseName;
    private String courseNo;
    private BigDecimal credit;
    private String courseType;
    private String teacherName;
    private String semester;
}