package com.jxust.grade.controller;

import com.jxust.grade.common.PageResult;
import com.jxust.grade.common.RequireRole;
import com.jxust.grade.common.Result;
import com.jxust.grade.entity.Major;
import com.jxust.grade.service.MajorService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/majors")
@RequiredArgsConstructor
public class MajorController {

    private final MajorService majorService;

    @GetMapping
    public Result<List<Major>> list() {
        return Result.success(majorService.list());
    }

    @GetMapping("/page")
    public Result<PageResult<Major>> page(@RequestParam(defaultValue = "1") int page,
                                          @RequestParam(defaultValue = "10") int size,
                                          @RequestParam(required = false) String keyword) {
        return Result.success(majorService.page(page, size, keyword));
    }

    @PostMapping
    @RequireRole("ADMIN")
    public Result<Major> create(@RequestBody Major major) {
        return Result.success(majorService.create(major));
    }

    @PutMapping("/{id}")
    @RequireRole("ADMIN")
    public Result<Major> update(@PathVariable Long id, @RequestBody Major major) {
        return Result.success(majorService.update(id, major));
    }

    @DeleteMapping("/{id}")
    @RequireRole("ADMIN")
    public Result<Void> delete(@PathVariable Long id) {
        majorService.delete(id);
        return Result.success();
    }
}