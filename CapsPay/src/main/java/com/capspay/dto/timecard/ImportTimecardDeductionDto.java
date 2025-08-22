package com.capspay.dto.timecard;

import lombok.Data;

import java.math.BigDecimal;

@Data
public class ImportTimecardDeductionDto {
    private Integer deductionTypeId;
    private BigDecimal rate;
}
