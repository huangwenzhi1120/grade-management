package com.jxust.grade.service;

import com.jxust.grade.common.BusinessException;
import com.jxust.grade.common.PageResult;
import com.jxust.grade.entity.Course;
import com.jxust.grade.mapper.CourseMapper;
import com.jxust.grade.mapper.TeachingClassMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;

@Service
@RequiredArgsConstructor
public class CourseService {

    private final CourseMapper courseMapper;
    private final TeachingClassMapper teachingClassMapper;

    public PageResult<Course> page(int page, int size, String keyword, String courseType) {
        int offset = Math.max(0, (page - 1) * size);
        return new PageResult<>(courseMapper.count(keyword, courseType), page, size,
                courseMapper.findPage(keyword, courseType, offset, size));
    }

    public List<Course> all() {
        return courseMapper.findAll();
    }

    public Course create(Course course) {
        validate(course, 0L);
        courseMapper.insert(course);
        return course;
    }

    public Course update(Long id, Course course) {
        if (courseMapper.findById(id) == null) {
            throw new BusinessException("课程不存在");
        }
        course.setId(id);
        validate(course, id);
        courseMapper.update(course);
        return course;
    }

    private void validate(Course course, Long id) {
        if (course.getCourseNo() == null || course.getCourseNo().isBlank()
                || course.getName() == null || course.getName().isBlank()) {
            throw new BusinessException("课程号和课程名称不能为空");
        }
        if (course.getCredit() == null || course.getCredit().compareTo(BigDecimal.ZERO) <= 0) {
            throw new BusinessException("学分必须大于 0");
        }
        if (course.getCredit().compareTo(new BigDecimal("20")) > 0) {
            throw new BusinessException("学分不能超过 20");
        }
        if (course.getHours() == null || course.getHours() <= 0) {
            throw new BusinessException("学时必须大于 0");
        }
        if (course.getCourseType() == null || course.getCourseType().isBlank()) {
            course.setCourseType("必修");
        }
        if (!"必修".equals(course.getCourseType()) && !"选修".equals(course.getCourseType())) {
            throw new BusinessException("课程类型只能为必修或选修");
        }
        if (course.getDepartment() == null || course.getDepartment().isBlank()) {
            course.setDepartment("工业软件学院");
        }
        if (courseMapper.countByNo(course.getCourseNo().trim(), id) > 0) {
            throw new BusinessException("课程号已存在");
        }
    }

    public void delete(Long id) {
        if (teachingClassMapper.countByCourse(id) > 0) {
            throw new BusinessException("该课程已开课，无法删除");
        }
        courseMapper.deleteById(id);
    }
}