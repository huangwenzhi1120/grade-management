package com.jxust.grade.service;

import com.jxust.grade.common.BusinessException;
import com.jxust.grade.common.PageResult;
import com.jxust.grade.common.UserContext;
import com.jxust.grade.dto.ScoreBatchRequest;
import com.jxust.grade.dto.ScoreItem;
import com.jxust.grade.entity.CourseSelection;
import com.jxust.grade.entity.Score;
import com.jxust.grade.entity.TeachingClass;
import com.jxust.grade.mapper.CourseSelectionMapper;
import com.jxust.grade.mapper.ScoreMapper;
import com.jxust.grade.mapper.TeachingClassMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class ScoreService {

    private final ScoreMapper scoreMapper;
    private final CourseSelectionMapper selectionMapper;
    private final TeachingClassMapper teachingClassMapper;

    private BigDecimal checkRange(BigDecimal value, String label) {
        if (value == null) {
            throw new BusinessException(label + "不能为空");
        }
        if (value.compareTo(BigDecimal.ZERO) < 0 || value.compareTo(new BigDecimal("100")) > 0) {
            throw new BusinessException(label + "必须在 0 到 100 之间");
        }
        return value;
    }

    /** 教务管理员或授课教师可以查看教学班成绩录入表 */
    public List<CourseSelection> listForEntry(Long tcId) {
        var user = UserContext.require();
        TeachingClass tc = teachingClassMapper.findById(tcId);
        if (tc == null) {
            throw new BusinessException("教学班不存在");
        }
        if ("TEACHER".equals(user.getRole()) && !tc.getTeacherId().equals(user.getRefId())) {
            throw new BusinessException(403, "只能查看本人授课的教学班");
        }
        if (!"ADMIN".equals(user.getRole()) && !"TEACHER".equals(user.getRole())) {
            throw new BusinessException(403, "无权限访问");
        }
        return selectionMapper.listByTeachingClass(tcId);
    }

    @Transactional
    public int saveBatch(ScoreBatchRequest req) {
        var user = UserContext.require();
        TeachingClass tc = teachingClassMapper.findById(req.getTeachingClassId());
        if (tc == null) {
            throw new BusinessException("教学班不存在");
        }
        if (!"TEACHER".equals(user.getRole()) || !tc.getTeacherId().equals(user.getRefId())) {
            throw new BusinessException(403, "只能录入本人授课教学班的成绩");
        }
        LocalDateTime now = LocalDateTime.now();
        int saved = 0;
        for (ScoreItem item : req.getItems()) {
            BigDecimal usual = checkRange(item.getUsualScore(), "平时成绩");
            BigDecimal exam = checkRange(item.getExamScore(), "期末成绩");
            CourseSelection selection = selectionMapper.findByStudentAndTc(item.getStudentId(), tc.getId());
            if (selection == null) {
                throw new BusinessException("学生（ID=" + item.getStudentId() + "）未选修该教学班");
            }
            BigDecimal total = ScoreCalculator.calcTotal(usual, exam);
            BigDecimal gp = ScoreCalculator.calcGradePoint(total);
            Score exist = scoreMapper.findByStudentAndTc(item.getStudentId(), tc.getId());
            if (exist != null) {
                if (exist.getStatus() != null && exist.getStatus() == 2) {
                    throw new BusinessException("学生 " + selection.getStudentName() + " 的成绩已发布，不能修改");
                }
                exist.setUsualScore(usual);
                exist.setExamScore(exam);
                exist.setTotalScore(total);
                exist.setGradePoint(gp);
                exist.setStatus(1);
                exist.setUpdatedAt(now);
                scoreMapper.update(exist);
            } else {
                Score score = new Score();
                score.setStudentId(item.getStudentId());
                score.setTeachingClassId(tc.getId());
                score.setUsualScore(usual);
                score.setExamScore(exam);
                score.setTotalScore(total);
                score.setGradePoint(gp);
                score.setStatus(1);
                score.setCreatedAt(now);
                score.setUpdatedAt(now);
                scoreMapper.insert(score);
            }
            saved++;
        }
        return saved;
    }

    @Transactional
    public int publish(Long tcId) {
        var user = UserContext.require();
        TeachingClass tc = teachingClassMapper.findById(tcId);
        if (tc == null) {
            throw new BusinessException("教学班不存在");
        }
        if (!"TEACHER".equals(user.getRole()) || !tc.getTeacherId().equals(user.getRefId())) {
            throw new BusinessException(403, "只能发布本人授课教学班的成绩");
        }
        int total = scoreMapper.findTotalsByTc(tcId).size();
        if (total == 0) {
            throw new BusinessException("尚未录入任何成绩，无法发布");
        }
        return scoreMapper.publishByTc(tcId, LocalDateTime.now());
    }

    @Transactional
    public int revoke(Long tcId) {
        TeachingClass tc = teachingClassMapper.findById(tcId);
        if (tc == null) {
            throw new BusinessException("教学班不存在");
        }
        return scoreMapper.revokeByTc(tcId, LocalDateTime.now());
    }

    public PageResult<Score> page(int page, int size, Long teachingClassId, String semester,
                                  Integer status, String keyword) {
        var user = UserContext.require();
        Long teacherId = null;
        if ("TEACHER".equals(user.getRole())) {
            teacherId = user.getRefId();
        } else if (!"ADMIN".equals(user.getRole())) {
            throw new BusinessException(403, "无权限访问");
        }
        int offset = Math.max(0, (page - 1) * size);
        return new PageResult<>(scoreMapper.countPage(teachingClassId, teacherId, semester, status, keyword),
                page, size, scoreMapper.findPage(teachingClassId, teacherId, semester, status, keyword, offset, size));
    }

    public List<Score> myScores() {
        Long studentId = UserContext.require().getRefId();
        return scoreMapper.findPublishedByStudent(studentId);
    }

    /** 教学班成绩统计：平均分、最高/最低分、及格率、优秀率与分数段分布 */
    public Map<String, Object> stats(Long tcId) {
        var user = UserContext.require();
        TeachingClass tc = teachingClassMapper.findById(tcId);
        if (tc == null) {
            throw new BusinessException("教学班不存在");
        }
        if ("TEACHER".equals(user.getRole()) && !tc.getTeacherId().equals(user.getRefId())) {
            throw new BusinessException(403, "只能查看本人授课教学班的统计");
        }
        List<BigDecimal> totals = scoreMapper.findTotalsByTc(tcId);
        Map<String, Object> map = new HashMap<>();
        map.put("teachingClass", tc);
        int[] buckets = new int[5]; // <60, 60-69, 70-79, 80-89, 90-100
        double sum = 0, max = Double.MIN_VALUE, min = Double.MAX_VALUE;
        int pass = 0, excellent = 0;
        for (BigDecimal t : totals) {
            double v = t.doubleValue();
            sum += v;
            max = Math.max(max, v);
            min = Math.min(min, v);
            if (v >= 60) pass++;
            if (v >= 90) excellent++;
            if (v < 60) buckets[0]++;
            else if (v < 70) buckets[1]++;
            else if (v < 80) buckets[2]++;
            else if (v < 90) buckets[3]++;
            else buckets[4]++;
        }
        int n = totals.size();
        map.put("count", n);
        map.put("selectedCount", selectionMapper.countByTc(tcId));
        map.put("avgScore", n == 0 ? 0 : Math.round(sum / n * 10) / 10.0);
        map.put("maxScore", n == 0 ? 0 : max);
        map.put("minScore", n == 0 ? 0 : min);
        map.put("passRate", n == 0 ? 0 : Math.round(pass * 1000.0 / n) / 10.0);
        map.put("excellentRate", n == 0 ? 0 : Math.round(excellent * 1000.0 / n) / 10.0);
        map.put("publishedCount", scoreMapper.countPublishedByTc(tcId));
        String[] labels = {"不及格(<60)", "及格(60-69)", "中等(70-79)", "良好(80-89)", "优秀(90-100)"};
        List<Map<String, Object>> dist = new java.util.ArrayList<>();
        for (int i = 0; i < 5; i++) {
            Map<String, Object> d = new HashMap<>();
            d.put("name", labels[i]);
            d.put("value", buckets[i]);
            dist.add(d);
        }
        map.put("distribution", dist);
        return map;
    }
}