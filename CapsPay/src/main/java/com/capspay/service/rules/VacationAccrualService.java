package com.capspay.service.rules;

import com.capspay.dto.rules.VacationAccrualDto;
import com.capspay.model.rules.VacationAccrual;
import com.capspay.model.rules.VacationAccrualEmployee;

import java.time.LocalDate;

public interface VacationAccrualService {
    VacationAccrual saveVacationAccrual(VacationAccrual vacationAccrual);
    VacationAccrual fetchVacationAccrual(Integer clientId);
    VacationAccrualEmployee getDateOfJoining(Integer clientId, Integer eorEmployeeId);
    VacationAccrualEmployee saveVacationAccrualEmployee(VacationAccrualEmployee vacationAccrualEmployee);
    VacationAccrualDto getVacationEmployeeDetails(Integer clientId);
}