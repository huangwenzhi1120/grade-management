package com.jxust.grade.entity;

import lombok.Data;

@Data
public class Teacher {
    private Long id;
    private String teacherNo;
    private String name;
    private String gender;
    private String title;
    private String department;
    private String phone;
    private String email;
}