package com.capspay.dto.timecard;

import lombok.Data;

import java.math.BigDecimal;

@Data
public class GenericTimecardGrossDto {
    private BigDecimal amount;
    private Integer paymentTypeId;
    private String workStartDate;
    private String workEndDate;
    private BigDecimal units;
    private Integer projectLocationId;
    private BigDecimal scale;
    private String workState;
    private String workCountry;
    private String workLocation;
    private String geoCode;
    private Integer isHomeState;
    private String payType;
    private String unionId;
    private Integer contractUnionId;
    private Integer unionLocalId;
    private String contractName;
    private Integer contractUnionScheduleId;
    private Integer contractUnionScheduleOccupationId;
    private Integer contractId;
    private String occupationCode;
    private String occupationDescription;
    private BigDecimal amountBDefault;
    private BigDecimal unitbDefault;
}
