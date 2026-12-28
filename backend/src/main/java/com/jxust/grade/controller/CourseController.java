package com.jxust.grade.controller;

import com.jxust.grade.common.PageResult;
import com.jxust.grade.common.RequireRole;
import com.jxust.grade.common.Result;
import com.jxust.grade.entity.Course;
import com.jxust.grade.service.CourseService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/courses")
@RequiredArgsConstructor
public class CourseController {

    private final CourseService courseService;

    @GetMapping("/page")
    public Result<PageResult<Course>> page(@RequestParam(defaultValue = "1") int page,
                                           @RequestParam(defaultValue = "10") int size,
                                           @RequestParam(required = false) String keyword,
                                           @RequestParam(required = false) String courseType) {
        return Result.success(courseService.page(page, size, keyword, courseType));
    }

    @GetMapping
    public Result<List<Course>> all() {
        return Result.success(courseService.all());
    }

    @PostMapping
    @RequireRole("ADMIN")
    public Result<Course> create(@RequestBody Course course) {
        return Result.success(courseService.create(course));
    }

    @PutMapping("/{id}")
    @RequireRole("ADMIN")
    public Result<Course> update(@PathVariable Long id, @RequestBody Course course) {
        return Result.success(courseService.update(id, course));
    }

    @DeleteMapping("/{id}")
    @RequireRole("ADMIN")
    public Result<Void> delete(@PathVariable Long id) {
        courseService.delete(id);
        return Result.success();
    }
}