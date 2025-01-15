package com.capspay.dto.timecard;

import lombok.Data;

import java.math.BigDecimal;

@Data
public class TimecardDiffTotalDto {
    private BigDecimal totalDiff;
    private Long timecardGrossId;
}
