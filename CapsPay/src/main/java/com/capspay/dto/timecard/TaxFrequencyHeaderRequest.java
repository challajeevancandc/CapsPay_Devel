package com.capspay.dto.timecard;

import lombok.Data;

@Data
public class TaxFrequencyHeaderRequest {
    private Long timecardHeaderId;
    private Long batchId;
    private Long ProjectId;
    private Long eorEmployeeId;

}
