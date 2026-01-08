package com.capspay.dto.timecard;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import lombok.Data;

import java.math.BigDecimal;

@Data
@JsonIgnoreProperties(ignoreUnknown = true)
public class ImportTimecardDeductionDto {
    private Integer deductionTypeId;
    private String deductionType;
    private BigDecimal rate;
    private String calcBy;
}
