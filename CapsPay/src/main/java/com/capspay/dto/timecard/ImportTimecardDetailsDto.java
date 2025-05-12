package com.capspay.dto.timecard;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Data
public class ImportTimecardDetailsDto {

    private LocalDate workStartDate;
    private LocalDate workEndDate;
    private String projectLocationCode;
    private String projectLocationZipCode;
    private Integer contractId;
    private Integer unionLocalId;
    private Integer scheduleId;
    private String occupationCode;
    private String costCode;
    private String costCodeDescription;
    private BigDecimal rate;
    private Integer payTypeUnits;
    private Integer payTypeCode;
    private String payTypeDescription;
    private String notes;
    private List<ImportTimecardMessageDto> errors;
    private List<ImportTimecardMessageDto> warnings;

}