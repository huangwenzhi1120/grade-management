package com.jxust.grade.service;

import com.jxust.grade.common.BusinessException;
import com.jxust.grade.common.JwtUtil;
import com.jxust.grade.common.LoginUser;
import com.jxust.grade.common.UserContext;
import com.jxust.grade.dto.LoginRequest;
import com.jxust.grade.dto.PasswordRequest;
import com.jxust.grade.entity.*;
import com.jxust.grade.mapper.*;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserMapper userMapper;
    private final StudentMapper studentMapper;
    private final TeacherMapper teacherMapper;
    private final JwtUtil jwtUtil;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    public Map<String, Object> login(LoginRequest req) {
        SysUser user = userMapper.findByUsername(req.getUsername().trim());
        if (user == null || !passwordEncoder.matches(req.getPassword(), user.getPassword())) {
            throw new BusinessException(400, "用户名或密码错误");
        }
        if (user.getStatus() == null || user.getStatus() != 1) {
            throw new BusinessException(400, "账号已被停用，请联系管理员");
        }
        LoginUser loginUser = new LoginUser(user.getId(), user.getUsername(), user.getRealName(), user.getRole(), user.getRefId());
        String token = jwtUtil.generate(loginUser);
        Map<String, Object> result = new HashMap<>();
        result.put("token", token);
        result.put("user", buildUserInfo(user));
        return result;
    }

    public Map<String, Object> me() {
        LoginUser loginUser = UserContext.require();
        SysUser user = userMapper.findById(loginUser.getUserId());
        if (user == null) {
            throw new BusinessException(401, "用户不存在");
        }
        return buildUserInfo(user);
    }

    private Map<String, Object> buildUserInfo(SysUser user) {
        Map<String, Object> info = new HashMap<>();
        info.put("id", user.getId());
        info.put("username", user.getUsername());
        info.put("realName", user.getRealName());
        info.put("role", user.getRole());
        info.put("refId", user.getRefId());
        info.put("phone", user.getPhone());
        info.put("email", user.getEmail());
        if ("STUDENT".equals(user.getRole()) && user.getRefId() != null) {
            Student s = studentMapper.findById(user.getRefId());
            if (s != null) {
                info.put("studentNo", s.getStudentNo());
                info.put("majorName", s.getMajorName());
                info.put("className", s.getClassName());
            }
        } else if ("TEACHER".equals(user.getRole()) && user.getRefId() != null) {
            Teacher t = teacherMapper.findById(user.getRefId());
            if (t != null) {
                info.put("teacherNo", t.getTeacherNo());
                info.put("title", t.getTitle());
                info.put("department", t.getDepartment());
            }
        }
        return info;
    }

    public void changePassword(PasswordRequest req) {
        LoginUser loginUser = UserContext.require();
        SysUser user = userMapper.findById(loginUser.getUserId());
        if (user == null || !passwordEncoder.matches(req.getOldPassword(), user.getPassword())) {
            throw new BusinessException("原密码不正确");
        }
        if (req.getOldPassword().equals(req.getNewPassword())) {
            throw new BusinessException("新密码不能与原密码相同");
        }
        userMapper.updatePassword(user.getId(), passwordEncoder.encode(req.getNewPassword()));
    }

    public String encode(String raw) {
        return passwordEncoder.encode(raw);
    }
}