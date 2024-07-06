package com.capspay.dto.timecard;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;

@Data
@Getter
@Setter
public class TimecardHeaderStatusDto {
    private Long timecardHeaderId;

    private int timecardStatus;

    private BigDecimal paidGross;

    private BigDecimal totalGross;

    private String batchErrorCount;
}
