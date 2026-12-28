package com.jxust.grade.service;

import com.jxust.grade.common.UserContext;
import com.jxust.grade.entity.Score;
import com.jxust.grade.entity.TeachingClass;
import com.jxust.grade.mapper.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;

@Service
@RequiredArgsConstructor
public class StatsService {

    private final StudentMapper studentMapper;
    private final TeacherMapper teacherMapper;
    private final CourseMapper courseMapper;
    private final ClazzMapper clazzMapper;
    private final MajorMapper majorMapper;
    private final TeachingClassMapper teachingClassMapper;
    private final ScoreMapper scoreMapper;

    public Map<String, Object> overview() {
        var user = UserContext.require();
        return switch (user.getRole()) {
            case "ADMIN" -> adminOverview();
            case "TEACHER" -> teacherOverview(user.getRefId());
            default -> studentOverview(user.getRefId());
        };
    }

    public Map<String, Object> adminOverview() {
        Map<String, Object> map = new LinkedHashMap<>();
        List<String> semesters = teachingClassMapper.findSemesters();
        String current = semesters.isEmpty() ? "" : semesters.get(0);
        map.put("studentCount", studentMapper.count(null, null, null));
        map.put("teacherCount", teacherMapper.count(null));
        map.put("courseCount", courseMapper.count(null, null));
        map.put("classCount", clazzMapper.count(null, null));
        map.put("majorCount", majorMapper.findAll().size());
        map.put("teachingClassCount", teachingClassMapper.count(null, null, null));
        map.put("currentSemester", current);
        map.put("semesters", semesters);

        List<BigDecimal> totals = current.isEmpty() ? List.of() : scoreMapper.findPublishedTotalsBySemester(current);
        map.put("currentAvgScore", avg(totals));
        map.put("currentPassRate", passRate(totals));
        map.put("currentScoreCount", totals.size());

        List<BigDecimal> allTotals = scoreMapper.findPublishedTotals();
        map.put("allAvgScore", avg(allTotals));
        map.put("allPassRate", passRate(allTotals));

        map.put("majorDistribution", normalizeList(studentMapper.countGroupByMajor(), "name", "value"));
        map.put("courseStats", normalizeList(scoreMapper.courseAvgStats(), "name", "avgScore", "cnt", "passRate"));
        return map;
    }

    /** 统一 Map 键名大小写（兼容 H2 与 MySQL 返回列标签的差异） */
    private List<Map<String, Object>> normalizeList(List<Map<String, Object>> raw, String... keys) {
        List<Map<String, Object>> result = new ArrayList<>();
        for (Map<String, Object> row : raw) {
            Map<String, Object> item = new LinkedHashMap<>();
            for (String key : keys) {
                Object value = null;
                for (Map.Entry<String, Object> e : row.entrySet()) {
                    if (e.getKey().equalsIgnoreCase(key)) {
                        value = e.getValue();
                        break;
                    }
                }
                item.put(key, value);
            }
            result.add(item);
        }
        return result;
    }

    public Map<String, Object> teacherOverview(Long teacherId) {
        Map<String, Object> map = new LinkedHashMap<>();
        List<TeachingClass> classes = teachingClassMapper.findPage(null, null, teacherId, 0, 200);
        int totalStudents = 0, publishedClasses = 0, pendingClasses = 0, scoredStudents = 0;
        List<Map<String, Object>> list = new ArrayList<>();
        for (TeachingClass tc : classes) {
            int published = scoreMapper.countPublishedByTc(tc.getId());
            totalStudents += tc.getSelectedCount() == null ? 0 : tc.getSelectedCount();
            scoredStudents += tc.getScoredCount() == null ? 0 : tc.getScoredCount();
            String status;
            if (tc.getScoredCount() == null || tc.getScoredCount() == 0) {
                status = "未录入";
                pendingClasses++;
            } else if (published >= tc.getScoredCount()) {
                status = "已发布";
                publishedClasses++;
            } else {
                status = "暂存未发布";
                pendingClasses++;
            }
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", tc.getId());
            item.put("classCode", tc.getClassCode());
            item.put("courseName", tc.getCourseName());
            item.put("semester", tc.getSemester());
            item.put("scheduleInfo", tc.getScheduleInfo());
            item.put("location", tc.getLocation());
            item.put("selectedCount", tc.getSelectedCount());
            item.put("scoredCount", tc.getScoredCount());
            item.put("publishedCount", published);
            item.put("scoreStatus", status);
            list.add(item);
        }
        map.put("classCount", classes.size());
        map.put("studentCount", totalStudents);
        map.put("publishedClasses", publishedClasses);
        map.put("pendingClasses", pendingClasses);
        map.put("scoredStudents", scoredStudents);
        map.put("classes", list);
        return map;
    }

    public Map<String, Object> studentOverview(Long studentId) {
        Map<String, Object> map = new LinkedHashMap<>();
        List<Score> scores = scoreMapper.findPublishedByStudent(studentId);
        double creditSum = 0, weightedGp = 0, totalSum = 0;
        double earnedCredits = 0;
        int passCount = 0;
        Map<String, List<Double>> bySemester = new TreeMap<>(Comparator.reverseOrder());
        String[] levels = {"优秀", "良好", "中等", "及格", "不及格"};
        Map<String, Integer> levelCount = new LinkedHashMap<>();
        for (String l : levels) {
            levelCount.put(l, 0);
        }
        for (Score s : scores) {
            double credit = s.getCredit() == null ? 0 : s.getCredit().doubleValue();
            double total = s.getTotalScore() == null ? 0 : s.getTotalScore().doubleValue();
            double gp = s.getGradePoint() == null ? 0 : s.getGradePoint().doubleValue();
            creditSum += credit;
            weightedGp += gp * credit;
            totalSum += total;
            if (total >= 60) {
                earnedCredits += credit;
                passCount++;
            }
            bySemester.computeIfAbsent(s.getSemester(), k -> new ArrayList<>()).add(total);
            levelCount.merge(ScoreCalculator.level(s.getTotalScore()), 1, Integer::sum);
        }
        map.put("courseCount", scores.size());
        map.put("avgScore", scores.isEmpty() ? 0 : round1(totalSum / scores.size()));
        map.put("gpa", creditSum == 0 ? 0 : round2(weightedGp / creditSum));
        map.put("earnedCredits", round1(earnedCredits));
        map.put("passRate", scores.isEmpty() ? 0 : round1(passCount * 100.0 / scores.size()));

        List<Map<String, Object>> trend = new ArrayList<>();
        List<String> sortedSemesters = new ArrayList<>(bySemester.keySet());
        Collections.sort(sortedSemesters);
        for (String sem : sortedSemesters) {
            List<Double> vals = bySemester.get(sem);
            double avg = vals.stream().mapToDouble(Double::doubleValue).average().orElse(0);
            Map<String, Object> t = new LinkedHashMap<>();
            t.put("semester", sem);
            t.put("avgScore", round1(avg));
            t.put("courseCount", vals.size());
            trend.add(t);
        }
        map.put("trend", trend);
        List<Map<String, Object>> levelDist = new ArrayList<>();
        for (String l : levels) {
            Map<String, Object> d = new LinkedHashMap<>();
            d.put("name", l);
            d.put("value", levelCount.get(l));
            levelDist.add(d);
        }
        map.put("levelDistribution", levelDist);
        return map;
    }

    private double avg(List<BigDecimal> totals) {
        if (totals == null || totals.isEmpty()) return 0;
        double sum = 0;
        for (BigDecimal b : totals) sum += b.doubleValue();
        return round1(sum / totals.size());
    }

    private double passRate(List<BigDecimal> totals) {
        if (totals == null || totals.isEmpty()) return 0;
        long pass = totals.stream().filter(t -> t.doubleValue() >= 60).count();
        return round1(pass * 100.0 / totals.size());
    }

    private double round1(double v) {
        return BigDecimal.valueOf(v).setScale(1, RoundingMode.HALF_UP).doubleValue();
    }

    private double round2(double v) {
        return BigDecimal.valueOf(v).setScale(2, RoundingMode.HALF_UP).doubleValue();
    }
}