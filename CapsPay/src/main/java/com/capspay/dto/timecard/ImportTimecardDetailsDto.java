package com.capspay.dto.timecard;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Data
public class ImportTimecardDetailsDto {

    private String workStartDate;
    private String workEndDate;

    private String projectLocationCode;
    private String projectLocationZipCode;

    private String locationZipCode;
    private String locationState;
    private String locationCity;
    private Integer isForeignLocation;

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
    private BigDecimal payTypeUnits;
    private Integer payTypeId;
    private String payTypeCode;
    private String payTypeCodeDescription;
    private String payType;
    private BigDecimal payAmount;
    private String notes;
    private List<ImportTimecardMessageDto> errors;
    private List<ImportTimecardMessageDto> warnings;

}