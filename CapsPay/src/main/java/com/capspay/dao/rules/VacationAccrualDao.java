package com.capspay.dao.rules;

import com.capspay.model.rules.VacationAccrual;

import java.util.List;

public interface VacationAccrualDao {
    VacationAccrual saveVacationAccrual(VacationAccrual vacationAccrual);
    List<VacationAccrual> fetchVacationAccrual(Integer waitPeriod);
}