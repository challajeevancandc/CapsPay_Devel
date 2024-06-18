package com.capspay.dao.rules;

import com.capspay.dto.rules.VacationAccrualDto;
import com.capspay.model.rules.VacationAccrual;
import com.capspay.model.rules.VacationAccrualEmployee;

import java.time.LocalDate;
import java.util.List;

public interface VacationAccrualDao {
    VacationAccrual saveVacationAccrual(VacationAccrual vacationAccrual);
    VacationAccrual fetchVacationAccrual(Integer waitPeriod);
    VacationAccrualEmployee getDateOfJoining(Integer clientId, Integer eorEmployeeId);
    VacationAccrualEmployee saveVacationAccrualEmployee(VacationAccrualEmployee vacationAccrualEmployee);
    VacationAccrualDto getVacationEmployeeDetails(Integer clientId);
}