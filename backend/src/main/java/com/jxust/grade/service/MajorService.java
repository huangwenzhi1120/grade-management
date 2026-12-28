package com.jxust.grade.service;

import com.jxust.grade.common.BusinessException;
import com.jxust.grade.common.PageResult;
import com.jxust.grade.entity.Major;
import com.jxust.grade.mapper.ClazzMapper;
import com.jxust.grade.mapper.MajorMapper;
import com.jxust.grade.mapper.StudentMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class MajorService {

    private final MajorMapper majorMapper;
    private final ClazzMapper clazzMapper;
    private final StudentMapper studentMapper;

    public List<Major> list() {
        return majorMapper.findAll();
    }

    public PageResult<Major> page(int page, int size, String keyword) {
        List<Major> all = majorMapper.findAll();
        List<Major> filtered = all.stream()
                .filter(m -> keyword == null || keyword.isBlank()
                        || m.getMajorName().contains(keyword) || m.getMajorCode().contains(keyword)
                        || m.getDepartment().contains(keyword))
                .toList();
        int from = Math.min((page - 1) * size, filtered.size());
        int to = Math.min(from + size, filtered.size());
        return new PageResult<>(filtered.size(), page, size, filtered.subList(from, to));
    }

    public Major create(Major major) {
        validate(major, 0L);
        majorMapper.insert(major);
        return major;
    }

    public Major update(Long id, Major major) {
        if (majorMapper.findById(id) == null) {
            throw new BusinessException("专业不存在");
        }
        major.setId(id);
        validate(major, id);
        majorMapper.update(major);
        return major;
    }

    private void validate(Major major, Long id) {
        if (major.getMajorCode() == null || major.getMajorCode().isBlank()
                || major.getMajorName() == null || major.getMajorName().isBlank()) {
            throw new BusinessException("专业代码和名称不能为空");
        }
        if (majorMapper.countByCode(major.getMajorCode().trim(), id) > 0) {
            throw new BusinessException("专业代码已存在");
        }
        if (majorMapper.countByName(major.getMajorName().trim(), id) > 0) {
            throw new BusinessException("专业名称已存在");
        }
        if (major.getDuration() == null) {
            major.setDuration(4);
        }
    }

    public void delete(Long id) {
        if (clazzMapper.countByMajor(id) > 0 || studentMapper.countByMajor(id) > 0) {
            throw new BusinessException("该专业下存在班级或学生，无法删除");
        }
        majorMapper.deleteById(id);
    }
}