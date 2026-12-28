package com.jxust.grade.controller;

import com.jxust.grade.common.PageResult;
import com.jxust.grade.common.RequireRole;
import com.jxust.grade.common.Result;
import com.jxust.grade.dto.ScoreBatchRequest;
import com.jxust.grade.entity.CourseSelection;
import com.jxust.grade.entity.Score;
import com.jxust.grade.service.ScoreService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/scores")
@RequiredArgsConstructor
public class ScoreController {

    private final ScoreService scoreService;

    @GetMapping("/entry/{tcId}")
    @RequireRole({"ADMIN", "TEACHER"})
    public Result<List<CourseSelection>> entryList(@PathVariable Long tcId) {
        return Result.success(scoreService.listForEntry(tcId));
    }

    @PostMapping("/batch")
    @RequireRole("TEACHER")
    public Result<Map<String, Object>> saveBatch(@Valid @RequestBody ScoreBatchRequest req) {
        int saved = scoreService.saveBatch(req);
        return Result.success(Map.of("saved", saved));
    }

    @PostMapping("/publish/{tcId}")
    @RequireRole("TEACHER")
    public Result<Map<String, Object>> publish(@PathVariable Long tcId) {
        int count = scoreService.publish(tcId);
        return Result.success(Map.of("published", count));
    }

    @PostMapping("/revoke/{tcId}")
    @RequireRole("ADMIN")
    public Result<Map<String, Object>> revoke(@PathVariable Long tcId) {
        int count = scoreService.revoke(tcId);
        return Result.success(Map.of("revoked", count));
    }

    @GetMapping("/page")
    @RequireRole({"ADMIN", "TEACHER"})
    public Result<PageResult<Score>> page(@RequestParam(defaultValue = "1") int page,
                                          @RequestParam(defaultValue = "10") int size,
                                          @RequestParam(required = false) Long teachingClassId,
                                          @RequestParam(required = false) String semester,
                                          @RequestParam(required = false) Integer status,
                                          @RequestParam(required = false) String keyword) {
        return Result.success(scoreService.page(page, size, teachingClassId, semester, status, keyword));
    }

    @GetMapping("/my")
    @RequireRole("STUDENT")
    public Result<List<Score>> myScores() {
        return Result.success(scoreService.myScores());
    }

    @GetMapping("/stats/{tcId}")
    @RequireRole({"ADMIN", "TEACHER"})
    public Result<Map<String, Object>> stats(@PathVariable Long tcId) {
        return Result.success(scoreService.stats(tcId));
    }
}