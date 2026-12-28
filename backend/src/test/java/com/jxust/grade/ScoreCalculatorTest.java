package com.jxust.grade;

import com.jxust.grade.service.ScoreCalculator;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;

class ScoreCalculatorTest {

    @Test
    void totalScoreIsWeighted() {
        assertEquals(new BigDecimal("80.0"), ScoreCalculator.calcTotal(new BigDecimal("80"), new BigDecimal("80")));
        assertEquals(new BigDecimal("86.6"), ScoreCalculator.calcTotal(new BigDecimal("90.5"), new BigDecimal("84")));
    }

    @Test
    void gradePointMapping() {
        assertEquals(new BigDecimal("4.0"), ScoreCalculator.calcGradePoint(new BigDecimal("90.0")));
        assertEquals(new BigDecimal("3.7"), ScoreCalculator.calcGradePoint(new BigDecimal("85.0")));
        assertEquals(new BigDecimal("3.0"), ScoreCalculator.calcGradePoint(new BigDecimal("78.0")));
        assertEquals(new BigDecimal("1.0"), ScoreCalculator.calcGradePoint(new BigDecimal("60.0")));
        assertEquals(new BigDecimal("0.0"), ScoreCalculator.calcGradePoint(new BigDecimal("59.9")));
    }

    @Test
    void levelMapping() {
        assertEquals("优秀", ScoreCalculator.level(new BigDecimal("95")));
        assertEquals("良好", ScoreCalculator.level(new BigDecimal("80")));
        assertEquals("中等", ScoreCalculator.level(new BigDecimal("70")));
        assertEquals("及格", ScoreCalculator.level(new BigDecimal("60")));
        assertEquals("不及格", ScoreCalculator.level(new BigDecimal("59.9")));
    }
}