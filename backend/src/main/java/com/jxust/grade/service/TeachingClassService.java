package com.jxust.grade.service;

import com.jxust.grade.common.BusinessException;
import com.jxust.grade.common.PageResult;
import com.jxust.grade.entity.TeachingClass;
import com.jxust.grade.mapper.CourseMapper;
import com.jxust.grade.mapper.TeacherMapper;
import com.jxust.grade.mapper.TeachingClassMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class TeachingClassService {

    private final TeachingClassMapper teachingClassMapper;
    private final CourseMapper courseMapper;
    private final TeacherMapper teacherMapper;

    public PageResult<TeachingClass> page(int page, int size, String keyword, String semester, Long teacherId) {
        int offset = Math.max(0, (page - 1) * size);
        return new PageResult<>(teachingClassMapper.count(keyword, semester, teacherId), page, size,
                teachingClassMapper.findPage(keyword, semester, teacherId, offset, size));
    }

    public List<String> semesters() {
        return teachingClassMapper.findSemesters();
    }

    public TeachingClass detail(Long id) {
        TeachingClass tc = teachingClassMapper.findById(id);
        if (tc == null) {
            throw new BusinessException("教学班不存在");
        }
        return tc;
    }

    public TeachingClass create(TeachingClass tc) {
        validate(tc, 0L);
        if (tc.getClassCode() == null || tc.getClassCode().isBlank()) {
            String courseNo = courseMapper.findById(tc.getCourseId()).getCourseNo();
            int seq = teachingClassMapper.countByCourse(tc.getCourseId()) + 1;
            String code;
            do {
                code = String.format("TC-%s-%s-%02d", tc.getSemester(), courseNo, seq++);
            } while (teachingClassMapper.countByCode(code, 0L) > 0);
            tc.setClassCode(code);
        }
        teachingClassMapper.insert(tc);
        return tc;
    }

    public TeachingClass update(Long id, TeachingClass tc) {
        if (teachingClassMapper.findById(id) == null) {
            throw new BusinessException("教学班不存在");
        }
        tc.setId(id);
        validate(tc, id);
        if (tc.getClassCode() == null || tc.getClassCode().isBlank()) {
            tc.setClassCode(teachingClassMapper.findById(id).getClassCode());
        }
        teachingClassMapper.update(tc);
        return tc;
    }

    private void validate(TeachingClass tc, Long id) {
        if (tc.getCourseId() == null || courseMapper.findById(tc.getCourseId()) == null) {
            throw new BusinessException("课程不存在");
        }
        if (tc.getTeacherId() == null || teacherMapper.findById(tc.getTeacherId()) == null) {
            throw new BusinessException("授课教师不存在");
        }
        if (tc.getSemester() == null || tc.getSemester().isBlank()) {
            throw new BusinessException("学期不能为空");
        }
        if (tc.getCapacity() == null || tc.getCapacity() <= 0) {
            tc.setCapacity(40);
        }
        if (tc.getClassCode() != null && !tc.getClassCode().isBlank()
                && teachingClassMapper.countByCode(tc.getClassCode().trim(), id) > 0) {
            throw new BusinessException("教学班编号已存在");
        }
    }

    public void delete(Long id) {
        if (teachingClassMapper.countSelections(id) > 0) {
            throw new BusinessException("该教学班已有学生选课，无法删除");
        }
        teachingClassMapper.deleteById(id);
    }
}