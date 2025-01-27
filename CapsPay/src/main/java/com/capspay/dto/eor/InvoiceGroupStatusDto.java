package com.capspay.dto.eor;

import lombok.Data;

@Data
public class InvoiceGroupStatusDto {
    private Long invoiceGroupId;
    private String invoiceGroupStatus;
    private Long isFinalized;
    private Long isSentToAccounting;
    private Long isCheckPrinted;
    private Long isReadyToPrint;
    private Long approvalStatus;
}
