package com.capspay.dto.rules;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

@Data
@Setter
@Getter
public class VacationAccrualDto {
    private String maskedSSN;
    private String firstName;
    private String lastName;
    private String employeeType;
    private String hireDate;
    private float totalWorkedHours;
    private float totalVacationAccruedHours;
    private float totalVacationTakenHours;
    private float totalVacationAvailable;
    private String eligible;
    private String checkNumbers;
    private float workedHours;
    private float vacationAccruedHours;
}
