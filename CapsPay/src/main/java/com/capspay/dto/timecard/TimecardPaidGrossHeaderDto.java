package com.capspay.dto.timecard;

import java.math.BigDecimal;


import lombok.Data;
import lombok.Getter;
import lombok.Setter;

@Data
@Getter
@Setter
public class TimecardPaidGrossHeaderDto {
    private Long timecardHeaderId;
    private BigDecimal paidGross;
    private Long batchId;
    private Integer updateCount;
    private Integer eorId;
    private Integer updateUser;
}
