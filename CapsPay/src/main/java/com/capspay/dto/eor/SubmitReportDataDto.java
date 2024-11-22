package com.capspay.dto.eor;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

@Data
public class SubmitReportDataDto {
    private Integer updatedBy;
    private String invoiceGroupIds;
    private String source;
}
