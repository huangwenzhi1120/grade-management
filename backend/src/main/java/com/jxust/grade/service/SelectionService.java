package com.jxust.grade.service;

import com.jxust.grade.common.BusinessException;
import com.jxust.grade.common.PageResult;
import com.jxust.grade.common.UserContext;
import com.jxust.grade.entity.CourseSelection;
import com.jxust.grade.entity.Score;
import com.jxust.grade.entity.TeachingClass;
import com.jxust.grade.mapper.CourseSelectionMapper;
import com.jxust.grade.mapper.ScoreMapper;
import com.jxust.grade.mapper.TeachingClassMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class SelectionService {

    private final CourseSelectionMapper selectionMapper;
    private final TeachingClassMapper teachingClassMapper;
    private final ScoreMapper scoreMapper;

    public PageResult<CourseSelection> page(int page, int size, Long teachingClassId, String semester, String keyword) {
        int offset = Math.max(0, (page - 1) * size);
        return new PageResult<>(selectionMapper.count(null, teachingClassId, semester, keyword), page, size,
                selectionMapper.findPage(null, teachingClassId, semester, keyword, offset, size));
    }

    public List<CourseSelection> mySelections() {
        Long studentId = UserContext.require().getRefId();
        List<CourseSelection> list = selectionMapper.listByStudent(studentId);
        for (CourseSelection cs : list) {
            if (cs.getScoreStatus() == null || cs.getScoreStatus() != 2) {
                cs.setUsualScore(null);
                cs.setExamScore(null);
                cs.setTotalScore(null);
                cs.setGradePoint(null);
            }
        }
        return list;
    }

    @Transactional
    public CourseSelection select(Long tcId) {
        Long studentId = UserContext.require().getRefId();
        TeachingClass tc = teachingClassMapper.findById(tcId);
        if (tc == null) {
            throw new BusinessException("教学班不存在");
        }
        List<String> semesters = teachingClassMapper.findSemesters();
        String current = semesters.isEmpty() ? null : semesters.get(0);
        if (current == null || !current.equals(tc.getSemester())) {
            throw new BusinessException("仅可选当前学期（" + current + "）开设的课程");
        }
        CourseSelection exist = selectionMapper.findByStudentAndTc(studentId, tcId);
        if (exist != null) {
            throw new BusinessException("已选过该教学班，请勿重复选课");
        }
        int selected = selectionMapper.countByTc(tcId);
        if (selected >= tc.getCapacity()) {
            throw new BusinessException("教学班容量已满（" + tc.getCapacity() + " 人）");
        }
        List<CourseSelection> mine = selectionMapper.listByStudentAndSemester(studentId, tc.getSemester());
        for (CourseSelection cs : mine) {
            if (tc.getCourseNo().equals(cs.getCourseNo())) {
                throw new BusinessException("本学期已选课程《" + tc.getCourseName() + "》，不能重复选课");
            }
            if (tc.getScheduleInfo() != null && tc.getScheduleInfo().equals(cs.getScheduleInfo())) {
                throw new BusinessException("与已选课程《" + cs.getCourseName() + "》时间冲突（" + tc.getScheduleInfo() + "）");
            }
        }
        CourseSelection selection = new CourseSelection();
        selection.setStudentId(studentId);
        selection.setTeachingClassId(tcId);
        selection.setSelectTime(LocalDateTime.now());
        selectionMapper.insert(selection);
        return selectionMapper.findById(selection.getId());
    }

    @Transactional
    public void drop(Long id) {
        Long studentId = UserContext.require().getRefId();
        CourseSelection cs = selectionMapper.findById(id);
        if (cs == null) {
            throw new BusinessException("选课记录不存在");
        }
        if (!cs.getStudentId().equals(studentId)) {
            throw new BusinessException(403, "只能退选自己的课程");
        }
        if (cs.getScoreStatus() != null && cs.getScoreStatus() == 2) {
            throw new BusinessException("该课程成绩已发布，无法退课");
        }
        Score score = scoreMapper.findByStudentAndTc(studentId, cs.getTeachingClassId());
        if (score != null) {
            if (score.getStatus() != null && score.getStatus() == 2) {
                throw new BusinessException("该课程成绩已发布，无法退课");
            }
            scoreMapper.deleteByStudentAndTc(studentId, cs.getTeachingClassId());
        }
        selectionMapper.deleteById(id);
    }

    @Transactional
    public void adminDelete(Long id) {
        CourseSelection cs = selectionMapper.findById(id);
        if (cs == null) {
            throw new BusinessException("选课记录不存在");
        }
        if (cs.getScoreStatus() != null && cs.getScoreStatus() == 2) {
            throw new BusinessException("该选课成绩已发布，不能直接删除");
        }
        scoreMapper.deleteByStudentAndTc(cs.getStudentId(), cs.getTeachingClassId());
        selectionMapper.deleteById(id);
    }
}