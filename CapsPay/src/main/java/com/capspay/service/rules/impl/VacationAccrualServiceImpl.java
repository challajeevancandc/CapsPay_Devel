package com.capspay.service.rules.impl;

import com.capspay.dao.rules.VacationAccrualDao;
import com.capspay.model.rules.VacationAccrual;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.VacationAccrualService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;


@Service
public class VacationAccrualServiceImpl extends ConcurrencyControllServiceUtility implements VacationAccrualService {

	private static final Logger logger = LoggerFactory.getLogger(VacationAccrualServiceImpl.class);
    @Autowired
	private VacationAccrualDao vacationAccrualDao;

	@Override
	@Transactional
	public VacationAccrual saveVacationAccrual(VacationAccrual vacationAccrual) {
		logger.info("VacationAccrualServiceImpl -> saveVacationAccrual");
		return vacationAccrualDao.saveVacationAccrual(vacationAccrual);
	}


	@Override
	public VacationAccrual fetchVacationAccrual(Integer clientId) {
		logger.info("VacationAccrualServiceImpl -> fetchVacationAccrual");
		return vacationAccrualDao.fetchVacationAccrual(clientId);
	}
}