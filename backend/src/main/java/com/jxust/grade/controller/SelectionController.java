package com.jxust.grade.controller;

import com.jxust.grade.common.PageResult;
import com.jxust.grade.common.RequireRole;
import com.jxust.grade.common.Result;
import com.jxust.grade.dto.SelectionRequest;
import com.jxust.grade.entity.CourseSelection;
import com.jxust.grade.service.SelectionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/selections")
@RequiredArgsConstructor
public class SelectionController {

    private final SelectionService selectionService;

    @GetMapping("/page")
    @RequireRole({"ADMIN", "TEACHER"})
    public Result<PageResult<CourseSelection>> page(@RequestParam(defaultValue = "1") int page,
                                                    @RequestParam(defaultValue = "10") int size,
                                                    @RequestParam(required = false) Long teachingClassId,
                                                    @RequestParam(required = false) String semester,
                                                    @RequestParam(required = false) String keyword) {
        return Result.success(selectionService.page(page, size, teachingClassId, semester, keyword));
    }

    @GetMapping("/mine")
    @RequireRole("STUDENT")
    public Result<List<CourseSelection>> mine() {
        return Result.success(selectionService.mySelections());
    }

    @PostMapping
    @RequireRole("STUDENT")
    public Result<CourseSelection> select(@Valid @RequestBody SelectionRequest req) {
        return Result.success(selectionService.select(req.getTeachingClassId()));
    }

    @DeleteMapping("/{id}")
    @RequireRole("STUDENT")
    public Result<Void> drop(@PathVariable Long id) {
        selectionService.drop(id);
        return Result.success();
    }

    @DeleteMapping("/admin/{id}")
    @RequireRole("ADMIN")
    public Result<Void> adminDelete(@PathVariable Long id) {
        selectionService.adminDelete(id);
        return Result.success();
    }
}