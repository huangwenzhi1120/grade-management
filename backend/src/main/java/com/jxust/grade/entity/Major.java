package com.jxust.grade.entity;

import lombok.Data;

@Data
public class Major {
    private Long id;
    private String majorCode;
    private String majorName;
    private String department;
    private Integer duration;
}