package com.capspay.dto.timecard;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Data
@JsonIgnoreProperties(ignoreUnknown = true)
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
    private String tk1;
    private String tk2;
    private String tk3;
    private String tk4;
    private String tk5;
    private String tk6;
    private String tk7;
    private String tk8;
    private String tk9;
    private String tk10;
    private BigDecimal rate;
    private BigDecimal payTypeUnits;
    private Integer payTypeId;
    private String payTypeCode;
    private String payTypeCodeDescription;
    private String payType;
    private BigDecimal payAmount;
    private String notes;
    private String cpjn;
    private List<ImportTimecardMessageDto> errors;
    private List<ImportTimecardMessageDto> warnings;

}