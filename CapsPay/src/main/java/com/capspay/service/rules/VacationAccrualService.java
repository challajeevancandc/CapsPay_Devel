package com.capspay.service.rules;

import com.capspay.model.rules.VacationAccrual;

import java.util.List;

public interface VacationAccrualService {
    List<VacationAccrual> saveVacationAccrual(List<VacationAccrual> vacationAccrual);

    List<VacationAccrual> fetchVacationAccrual(Integer clientId);
}