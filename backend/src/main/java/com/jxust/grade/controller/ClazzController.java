package com.jxust.grade.controller;

import com.jxust.grade.common.PageResult;
import com.jxust.grade.common.RequireRole;
import com.jxust.grade.common.Result;
import com.jxust.grade.entity.Clazz;
import com.jxust.grade.service.ClazzService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/classes")
@RequiredArgsConstructor
public class ClazzController {

    private final ClazzService clazzService;

    @GetMapping("/page")
    public Result<PageResult<Clazz>> page(@RequestParam(defaultValue = "1") int page,
                                          @RequestParam(defaultValue = "10") int size,
                                          @RequestParam(required = false) String keyword,
                                          @RequestParam(required = false) Long majorId) {
        return Result.success(clazzService.page(page, size, keyword, majorId));
    }

    @GetMapping
    public Result<List<Clazz>> all() {
        return Result.success(clazzService.all());
    }

    @PostMapping
    @RequireRole("ADMIN")
    public Result<Clazz> create(@RequestBody Clazz clazz) {
        return Result.success(clazzService.create(clazz));
    }

    @PutMapping("/{id}")
    @RequireRole("ADMIN")
    public Result<Clazz> update(@PathVariable Long id, @RequestBody Clazz clazz) {
        return Result.success(clazzService.update(id, clazz));
    }

    @DeleteMapping("/{id}")
    @RequireRole("ADMIN")
    public Result<Void> delete(@PathVariable Long id) {
        clazzService.delete(id);
        return Result.success();
    }
}