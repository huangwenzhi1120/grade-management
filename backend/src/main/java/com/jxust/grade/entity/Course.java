package com.jxust.grade.entity;

import lombok.Data;

import java.math.BigDecimal;

@Data
public class Course {
    private Long id;
    private String courseNo;
    private String name;
    private BigDecimal credit;
    private Integer hours;
    private String courseType;
    private String department;
    private String description;
}