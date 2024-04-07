package com.capspay.service.rules;

import com.capspay.model.rules.VacationAccrual;

public interface VacationAccrualService {
    VacationAccrual saveVacationAccrual(VacationAccrual vacationAccrual);

    VacationAccrual fetchVacationAccrual(Integer clientId);
}