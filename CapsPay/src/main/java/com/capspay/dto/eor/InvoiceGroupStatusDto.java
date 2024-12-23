package com.capspay.dto.eor;

import lombok.Data;

@Data
public class InvoiceGroupStatusDto {
    private Long invoiceGroupId;
    private String invoiceGroupStatus;
    private Long isFinalized;
}
