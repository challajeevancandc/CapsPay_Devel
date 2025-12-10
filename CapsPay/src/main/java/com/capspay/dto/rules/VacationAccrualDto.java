package com.capspay.dto.rules;

import javax.persistence.Column;
import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.util.List;
@Data
@Setter
@Getter
public class VacationAccrualDto {
    private String last4SSN;
    private String firstName;
    private String lastName;
    private String employeeType;
    private String hireDate;
    private float vacationTaken;
    private float vacationAvailable;
    private String eligible;
    private String checkNumber;
    private float workedHours;
    private float vacationAccrued;
    private Integer eorEmployeeId;
    private String isExcludeFromCalculation;
    private String isFrontLoaded;
    private Double frontLoadHours;
    private Integer isOverride;
    private Double band1OverrideAccrualRate;
    private Double band2OverrideAccrualRate;
    private Double band3OverrideAccrualRate;
    private Double band4OverrideAccrualRate;
    private Double band5OverrideAccrualRate;
    private Integer isPerPayPeriod = 0;
    private BigDecimal flatUnits = BigDecimal.ZERO;
}
