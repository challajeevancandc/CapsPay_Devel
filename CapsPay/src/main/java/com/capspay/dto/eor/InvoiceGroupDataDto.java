package com.capspay.dto.eor;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

@Data
public class InvoiceGroupDataDto {
    private Integer updatedBy;
    private  Integer invoiceGroupId;
    private String invoiceGroupIds;
    private String invoiceNumber;
    private Integer eorId;

}
