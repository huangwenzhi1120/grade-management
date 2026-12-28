package com.jxust.grade.controller;

import com.jxust.grade.common.PageResult;
import com.jxust.grade.common.RequireRole;
import com.jxust.grade.common.Result;
import com.jxust.grade.entity.TeachingClass;
import com.jxust.grade.service.TeachingClassService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/teaching-classes")
@RequiredArgsConstructor
public class TeachingClassController {

    private final TeachingClassService teachingClassService;

    @GetMapping
    public Result<PageResult<TeachingClass>> page(@RequestParam(defaultValue = "1") int page,
                                                  @RequestParam(defaultValue = "10") int size,
                                                  @RequestParam(required = false) String keyword,
                                                  @RequestParam(required = false) String semester,
                                                  @RequestParam(required = false) Long teacherId) {
        return Result.success(teachingClassService.page(page, size, keyword, semester, teacherId));
    }

    @GetMapping("/semesters")
    public Result<List<String>> semesters() {
        return Result.success(teachingClassService.semesters());
    }

    @GetMapping("/{id}")
    public Result<TeachingClass> detail(@PathVariable Long id) {
        return Result.success(teachingClassService.detail(id));
    }

    @PostMapping
    @RequireRole("ADMIN")
    public Result<TeachingClass> create(@RequestBody TeachingClass tc) {
        return Result.success(teachingClassService.create(tc));
    }

    @PutMapping("/{id}")
    @RequireRole("ADMIN")
    public Result<TeachingClass> update(@PathVariable Long id, @RequestBody TeachingClass tc) {
        return Result.success(teachingClassService.update(id, tc));
    }

    @DeleteMapping("/{id}")
    @RequireRole("ADMIN")
    public Result<Void> delete(@PathVariable Long id) {
        teachingClassService.delete(id);
        return Result.success();
    }
}