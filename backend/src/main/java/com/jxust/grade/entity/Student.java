package com.jxust.grade.entity;

import lombok.Data;

import java.time.LocalDate;

@Data
public class Student {
    private Long id;
    private String studentNo;
    private String name;
    private String gender;
    private LocalDate birthday;
    private Long majorId;
    private Long classId;
    private String phone;
    private String email;
    private Integer enrollmentYear;
    private Integer status;
    /** 关联展示字段 */
    private String majorName;
    private String className;
}