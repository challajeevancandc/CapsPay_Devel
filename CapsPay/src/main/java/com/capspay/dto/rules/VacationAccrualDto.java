package com.capspay.dto.rules;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;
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
    private float VacationTaken;
    private float VacationAvailable;
    private String eligible;
    private String checkNumber;
    private float workedHours;
    private float vacationAccrued;
    private Integer eorEmployeeId;
    private Integer isExcludeFromCalculation;

}
