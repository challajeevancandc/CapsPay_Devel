package com.capspay.dto.eor;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

@Data
@Getter
@Setter
public class InvoiceNumberSageExportDto {
    private Integer invoiceNum;
    private Integer eorId;
    private Long invoiceId;
}
