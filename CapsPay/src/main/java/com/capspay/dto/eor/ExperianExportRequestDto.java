package com.capspay.dto.eor;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.io.Serializable;
import java.util.Date;

@Data
@Getter
@Setter
public class ExperianExportRequestDto implements Serializable {
    private Integer invoiceGroupFrom;
    private Integer invoiceGroupTo;
    private String invoiceDateFrom;
    private String invoiceDateTo;
    private String reportFormat;
    private Integer userId;
    private Integer eorId;
    private Integer fileType;
}
