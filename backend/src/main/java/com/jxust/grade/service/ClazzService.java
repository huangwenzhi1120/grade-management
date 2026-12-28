package com.jxust.grade.service;

import com.jxust.grade.common.BusinessException;
import com.jxust.grade.common.PageResult;
import com.jxust.grade.entity.Clazz;
import com.jxust.grade.mapper.ClazzMapper;
import com.jxust.grade.mapper.MajorMapper;
import com.jxust.grade.mapper.StudentMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class ClazzService {

    private final ClazzMapper clazzMapper;
    private final MajorMapper majorMapper;
    private final StudentMapper studentMapper;

    public PageResult<Clazz> page(int page, int size, String keyword, Long majorId) {
        int offset = Math.max(0, (page - 1) * size);
        return new PageResult<>(clazzMapper.count(keyword, majorId), page, size,
                clazzMapper.findPage(keyword, majorId, offset, size));
    }

    public List<Clazz> all() {
        return clazzMapper.findAll();
    }

    public Clazz create(Clazz clazz) {
        validate(clazz, 0L);
        clazzMapper.insert(clazz);
        return clazz;
    }

    public Clazz update(Long id, Clazz clazz) {
        if (clazzMapper.findById(id) == null) {
            throw new BusinessException("班级不存在");
        }
        clazz.setId(id);
        validate(clazz, id);
        clazzMapper.update(clazz);
        return clazz;
    }

    private void validate(Clazz clazz, Long id) {
        if (clazz.getClassName() == null || clazz.getClassName().isBlank()) {
            throw new BusinessException("班级名称不能为空");
        }
        if (clazz.getMajorId() == null || majorMapper.findById(clazz.getMajorId()) == null) {
            throw new BusinessException("所属专业不存在");
        }
        if (clazz.getGrade() == null) {
            throw new BusinessException("年级不能为空");
        }
        if (clazzMapper.countByName(clazz.getClassName().trim(), id) > 0) {
            throw new BusinessException("班级名称已存在");
        }
    }

    public void delete(Long id) {
        if (studentMapper.countByClass(id) > 0) {
            throw new BusinessException("该班级下存在学生，无法删除");
        }
        clazzMapper.deleteById(id);
    }
}