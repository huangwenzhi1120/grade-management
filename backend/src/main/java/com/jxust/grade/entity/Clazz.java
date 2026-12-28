package com.jxust.grade.entity;

import lombok.Data;

@Data
public class Clazz {
    private Long id;
    private String className;
    private Long majorId;
    private Integer grade;
    private String counselor;
    /** 关联展示字段 */
    private String majorName;
    private Integer studentCount;
}