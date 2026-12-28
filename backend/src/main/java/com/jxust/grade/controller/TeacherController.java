package com.jxust.grade.controller;

import com.jxust.grade.common.PageResult;
import com.jxust.grade.common.RequireRole;
import com.jxust.grade.common.Result;
import com.jxust.grade.entity.Teacher;
import com.jxust.grade.service.TeacherService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/teachers")
@RequiredArgsConstructor
@RequireRole("ADMIN")
public class TeacherController {

    private final TeacherService teacherService;

    @GetMapping
    public Result<PageResult<Teacher>> page(@RequestParam(defaultValue = "1") int page,
                                            @RequestParam(defaultValue = "10") int size,
                                            @RequestParam(required = false) String keyword) {
        return Result.success(teacherService.page(page, size, keyword));
    }

    @GetMapping("/all")
    public Result<List<Teacher>> all() {
        return Result.success(teacherService.all());
    }

    @PostMapping
    public Result<Teacher> create(@RequestBody Teacher teacher) {
        return Result.success(teacherService.create(teacher));
    }

    @PutMapping("/{id}")
    public Result<Teacher> update(@PathVariable Long id, @RequestBody Teacher teacher) {
        return Result.success(teacherService.update(id, teacher));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        teacherService.delete(id);
        return Result.success();
    }
}