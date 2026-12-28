package com.jxust.grade.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class SelectionRequest {
    @NotNull(message = "请选择教学班")
    private Long teachingClassId;
}