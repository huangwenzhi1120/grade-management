package com.jxust.grade.service;

import com.jxust.grade.common.BusinessException;
import com.jxust.grade.common.PageResult;
import com.jxust.grade.entity.Student;
import com.jxust.grade.entity.SysUser;
import com.jxust.grade.mapper.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class StudentService {

    private final StudentMapper studentMapper;
    private final ClazzMapper clazzMapper;
    private final MajorMapper majorMapper;
    private final UserMapper userMapper;
    private final CourseSelectionMapper selectionMapper;
    private final AuthService authService;

    public PageResult<Student> page(int page, int size, String keyword, Long majorId, Long classId) {
        int offset = Math.max(0, (page - 1) * size);
        return new PageResult<>(studentMapper.count(keyword, majorId, classId), page, size,
                studentMapper.findPage(keyword, majorId, classId, offset, size));
    }

    public Student detail(Long id) {
        Student s = studentMapper.findById(id);
        if (s == null) {
            throw new BusinessException("学生不存在");
        }
        return s;
    }

    @Transactional
    public Student create(Student student) {
        validate(student, 0L);
        student.setStatus(student.getStatus() == null ? 1 : student.getStatus());
        studentMapper.insert(student);
        SysUser user = new SysUser();
        user.setUsername(student.getStudentNo());
        user.setPassword(authService.encode("123456"));
        user.setRealName(student.getName());
        user.setRole("STUDENT");
        user.setRefId(student.getId());
        user.setPhone(student.getPhone());
        user.setEmail(student.getEmail());
        user.setStatus(1);
        user.setCreatedAt(LocalDateTime.now());
        userMapper.insert(user);
        return student;
    }

    @Transactional
    public Student update(Long id, Student student) {
        Student old = studentMapper.findById(id);
        if (old == null) {
            throw new BusinessException("学生不存在");
        }
        student.setId(id);
        validate(student, id);
        boolean noChanged = !old.getStudentNo().equals(student.getStudentNo());
        if (noChanged && userMapper.countByUsername(student.getStudentNo()) > 0) {
            throw new BusinessException("新学号已被其他账号使用");
        }
        studentMapper.update(student);
        if (noChanged) {
            userMapper.deleteByUsername(old.getStudentNo());
            SysUser user = new SysUser();
            user.setUsername(student.getStudentNo());
            user.setPassword(authService.encode("123456"));
            user.setRealName(student.getName());
            user.setRole("STUDENT");
            user.setRefId(id);
            user.setPhone(student.getPhone());
            user.setEmail(student.getEmail());
            user.setStatus(1);
            user.setCreatedAt(LocalDateTime.now());
            userMapper.insert(user);
        } else {
            SysUser exist = userMapper.findByUsername(student.getStudentNo());
            if (exist != null) {
                exist.setRealName(student.getName());
                exist.setPhone(student.getPhone());
                exist.setEmail(student.getEmail());
                userMapper.updateProfile(exist);
            }
        }
        return student;
    }

    @Transactional
    public void delete(Long id) {
        Student old = studentMapper.findById(id);
        if (old == null) {
            throw new BusinessException("学生不存在");
        }
        if (selectionMapper.countByStudent(id) > 0) {
            throw new BusinessException("该学生存在选课记录，无法删除");
        }
        studentMapper.deleteById(id);
        userMapper.deleteByUsername(old.getStudentNo());
    }

    private void validate(Student student, Long id) {
        if (student.getStudentNo() == null || student.getStudentNo().isBlank()
                || student.getName() == null || student.getName().isBlank()) {
            throw new BusinessException("学号和姓名不能为空");
        }
        if (student.getMajorId() == null || majorMapper.findById(student.getMajorId()) == null) {
            throw new BusinessException("所属专业不存在");
        }
        if (student.getClassId() == null || clazzMapper.findById(student.getClassId()) == null) {
            throw new BusinessException("所属班级不存在");
        }
        if (student.getEnrollmentYear() == null) {
            var clazz = clazzMapper.findById(student.getClassId());
            student.setEnrollmentYear(clazz != null ? clazz.getGrade() : 2024);
        }
        if (student.getStatus() == null) {
            student.setStatus(1);
        }
        if (student.getGender() == null || student.getGender().isBlank()) {
            student.setGender("男");
        }
        if (studentMapper.countByNo(student.getStudentNo().trim(), id) > 0) {
            throw new BusinessException("学号已存在");
        }
    }
}