package com.jxust.grade.service;

import com.jxust.grade.common.BusinessException;
import com.jxust.grade.common.PageResult;
import com.jxust.grade.entity.SysUser;
import com.jxust.grade.entity.Teacher;
import com.jxust.grade.mapper.TeacherMapper;
import com.jxust.grade.mapper.TeachingClassMapper;
import com.jxust.grade.mapper.UserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class TeacherService {

    private final TeacherMapper teacherMapper;
    private final TeachingClassMapper teachingClassMapper;
    private final UserMapper userMapper;
    private final AuthService authService;

    public PageResult<Teacher> page(int page, int size, String keyword) {
        int offset = Math.max(0, (page - 1) * size);
        return new PageResult<>(teacherMapper.count(keyword), page, size, teacherMapper.findPage(keyword, offset, size));
    }

    public List<Teacher> all() {
        return teacherMapper.findAll();
    }

    @Transactional
    public Teacher create(Teacher teacher) {
        validate(teacher, 0L);
        teacherMapper.insert(teacher);
        SysUser user = new SysUser();
        user.setUsername(teacher.getTeacherNo());
        user.setPassword(authService.encode("123456"));
        user.setRealName(teacher.getName());
        user.setRole("TEACHER");
        user.setRefId(teacher.getId());
        user.setPhone(teacher.getPhone());
        user.setEmail(teacher.getEmail());
        user.setStatus(1);
        user.setCreatedAt(LocalDateTime.now());
        userMapper.insert(user);
        return teacher;
    }

    @Transactional
    public Teacher update(Long id, Teacher teacher) {
        Teacher old = teacherMapper.findById(id);
        if (old == null) {
            throw new BusinessException("教师不存在");
        }
        teacher.setId(id);
        validate(teacher, id);
        boolean noChanged = !old.getTeacherNo().equals(teacher.getTeacherNo());
        if (noChanged && userMapper.countByUsername(teacher.getTeacherNo()) > 0) {
            throw new BusinessException("新工号已被其他账号使用");
        }
        teacherMapper.update(teacher);
        if (noChanged) {
            userMapper.deleteByUsername(old.getTeacherNo());
            SysUser user = new SysUser();
            user.setUsername(teacher.getTeacherNo());
            user.setPassword(authService.encode("123456"));
            user.setRealName(teacher.getName());
            user.setRole("TEACHER");
            user.setRefId(id);
            user.setPhone(teacher.getPhone());
            user.setEmail(teacher.getEmail());
            user.setStatus(1);
            user.setCreatedAt(LocalDateTime.now());
            userMapper.insert(user);
        } else {
            userMapper.updateProfile(buildUser(teacher));
        }
        return teacher;
    }

    private SysUser buildUser(Teacher teacher) {
        SysUser u = new SysUser();
        SysUser exist = userMapper.findByUsername(teacher.getTeacherNo());
        u.setId(exist != null ? exist.getId() : null);
        u.setUsername(teacher.getTeacherNo());
        u.setRealName(teacher.getName());
        u.setPhone(teacher.getPhone());
        u.setEmail(teacher.getEmail());
        return u;
    }

    @Transactional
    public void delete(Long id) {
        Teacher old = teacherMapper.findById(id);
        if (old == null) {
            throw new BusinessException("教师不存在");
        }
        if (teachingClassMapper.countByTeacher(id) > 0) {
            throw new BusinessException("该教师存在开课教学班，无法删除");
        }
        teacherMapper.deleteById(id);
        userMapper.deleteByUsername(old.getTeacherNo());
    }

    private void validate(Teacher teacher, Long id) {
        if (teacher.getTeacherNo() == null || teacher.getTeacherNo().isBlank()
                || teacher.getName() == null || teacher.getName().isBlank()) {
            throw new BusinessException("工号和姓名不能为空");
        }
        if (teacher.getGender() == null || teacher.getGender().isBlank()) {
            teacher.setGender("男");
        }
        if (teacher.getTitle() == null || teacher.getTitle().isBlank()) {
            teacher.setTitle("讲师");
        }
        if (teacher.getDepartment() == null || teacher.getDepartment().isBlank()) {
            teacher.setDepartment("信息工程学院");
        }
        if (teacherMapper.countByNo(teacher.getTeacherNo().trim(), id) > 0) {
            throw new BusinessException("工号已存在");
        }
    }
}