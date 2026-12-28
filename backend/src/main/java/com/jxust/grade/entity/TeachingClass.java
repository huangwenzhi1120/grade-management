package com.jxust.grade.entity;

import lombok.Data;

@Data
public class TeachingClass {
    private Long id;
    private String classCode;
    private Long courseId;
    private Long teacherId;
    private String semester;
    private Integer capacity;
    private String scheduleInfo;
    private String location;
    /** 关联展示字段 */
    private String courseName;
    private String courseNo;
    private java.math.BigDecimal credit;
    private String courseType;
    private String teacherName;
    private Integer selectedCount;
    private Integer scoredCount;
}