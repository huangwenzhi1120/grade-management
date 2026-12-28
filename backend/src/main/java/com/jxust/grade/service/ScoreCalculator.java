package com.jxust.grade.service;

import java.math.BigDecimal;
import java.math.RoundingMode;

/**
 * 成绩计算规则：总评 = 平时 * 40% + 期末 * 60%，并换算绩点与等级
 */
public final class ScoreCalculator {

    private ScoreCalculator() {
    }

    public static BigDecimal calcTotal(BigDecimal usual, BigDecimal exam) {
        return usual.multiply(new BigDecimal("0.4"))
                .add(exam.multiply(new BigDecimal("0.6")))
                .setScale(1, RoundingMode.HALF_UP);
    }

    public static BigDecimal calcGradePoint(BigDecimal total) {
        double t = total.doubleValue();
        if (t >= 90) return new BigDecimal("4.0");
        if (t >= 85) return new BigDecimal("3.7");
        if (t >= 82) return new BigDecimal("3.3");
        if (t >= 78) return new BigDecimal("3.0");
        if (t >= 75) return new BigDecimal("2.7");
        if (t >= 72) return new BigDecimal("2.3");
        if (t >= 68) return new BigDecimal("2.0");
        if (t >= 64) return new BigDecimal("1.5");
        if (t >= 60) return new BigDecimal("1.0");
        return BigDecimal.ZERO.setScale(1, RoundingMode.HALF_UP);
    }

    public static String level(BigDecimal total) {
        double t = total.doubleValue();
        if (t >= 90) return "优秀";
        if (t >= 80) return "良好";
        if (t >= 70) return "中等";
        if (t >= 60) return "及格";
        return "不及格";
    }
}