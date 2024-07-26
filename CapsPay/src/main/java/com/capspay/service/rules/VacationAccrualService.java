package com.capspay.service.rules;
import java.util.List;
import com.capspay.dto.rules.VacationAccrualDto;
import com.capspay.model.rules.VacationAccrual;
import com.capspay.model.rules.VacationAccrualEmployee;


public interface VacationAccrualService {
    VacationAccrual saveVacationAccrual(VacationAccrual vacationAccrual);
    VacationAccrual fetchVacationAccrual(Integer clientId);
    VacationAccrualEmployee getDateOfJoining(Integer clientId, Integer eorEmployeeId);
    VacationAccrualEmployee saveVacationAccrualEmployee(VacationAccrualEmployee vacationAccrualEmployee);
    List<VacationAccrualDto> getVacationEmployeeDetails(Integer clientId, Integer eorEmployeeId);
}