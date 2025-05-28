package com.capspay.dto.timecard;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Data
public class ImportTimecardDetailsDto {

    private String workStartDate;
    private String workEndDate;
    private String projectLocationCode;
    private String projectLocationZipCode;
    private Integer projectLocationId;
    private Integer contractId;
    private Integer contractUnionId;
    private Integer contractUnionScheduleId;
    private Integer contractUnionScheduleOccupationId;
    private String occupationCode;
    private String occupationDescription;
    private String costCode;
    private String costCodeDescription;
    private BigDecimal rate;
    private Integer payTypeUnits;
    private Integer payTypeId;
    private String payTypeCode;
    private String payTypeCodeDescription;
    private String payType;
    private String notes;
    private BigDecimal payAmount;
    private List<ImportTimecardMessageDto> errors;
    private List<ImportTimecardMessageDto> warnings;

}