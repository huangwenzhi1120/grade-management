package com.jxust.grade.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class ScoreItem {
    @NotNull(message = "学生不能为空")
    private Long studentId;
    @NotNull(message = "平时成绩不能为空")
    private BigDecimal usualScore;
    @NotNull(message = "期末成绩不能为空")
    private BigDecimal examScore;
}