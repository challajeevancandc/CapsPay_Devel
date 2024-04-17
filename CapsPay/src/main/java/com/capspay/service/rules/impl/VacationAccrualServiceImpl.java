package com.capspay.service.rules.impl;

import com.capspay.dao.rules.VacationAccrualDao;
import com.capspay.model.rules.VacationAccrual;
import com.capspay.model.rules.VacationAccrualEmployee;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.VacationAccrualService;
import com.capspay.utils.CommonUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;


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

	public VacationAccrualEmployee getDateOfJoining(Integer clientId, Integer eorEmployeeId) {
		logger.info("VacationAccrualServiceImpl -> getVacationAccrualDate "+clientId);
		return  vacationAccrualDao.getDateOfJoining(clientId,eorEmployeeId);
	}

	@Override
	@Transactional
	public VacationAccrualEmployee saveVacationAccrualEmployee(VacationAccrualEmployee vacationAccrualEmployee){
		logger.info("VacationAccrualServiceImpl -> saveVacationAccrualEmployee");
		vacationAccrualEmployee.setCurrentHours(vacationAccrualEmployee.getCurrentHours()==null?0.00:vacationAccrualEmployee.getCurrentHours());
		vacationAccrualEmployee.setCurrentAccrued(vacationAccrualEmployee.getCurrentAccrued()==null?0.00:vacationAccrualEmployee.getCurrentAccrued());
		vacationAccrualEmployee.setCurrentTaken(vacationAccrualEmployee.getCurrentTaken()==null?0.00:vacationAccrualEmployee.getCurrentTaken());
		vacationAccrualEmployee.setLastPaysheetId(vacationAccrualEmployee.getLastPaysheetId()==null? BigDecimal.ZERO:vacationAccrualEmployee.getLastPaysheetId());
		vacationAccrualEmployee.setIsEligible(vacationAccrualEmployee.getIsEligible()==null?0:vacationAccrualEmployee.getIsEligible());
		//vacationAccrualEmployee.setPreviousBalance(vacationAccrualEmployee.getPreviousBalance()==null?BigDecimal.ZERO:vacationAccrualEmployee.getPreviousBalance());
		vacationAccrualEmployee.setIsDeleted(vacationAccrualEmployee.getIsDeleted()==null?0:vacationAccrualEmployee.getIsDeleted());
		vacationAccrualEmployee.setIsEligible(vacationAccrualEmployee.getIsEligible()==null?0:vacationAccrualEmployee.getIsEligible());
		return vacationAccrualDao.saveVacationAccrualEmployee(vacationAccrualEmployee);
	}
}