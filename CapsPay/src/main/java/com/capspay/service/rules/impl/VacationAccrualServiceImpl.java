package com.capspay.service.rules.impl;

import com.capspay.dao.rules.VacationAccrualDao;
import com.capspay.dto.rules.VacationAccrualDto;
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
		vacationAccrualEmployee.setWorkedHours(vacationAccrualEmployee.getWorkedHours()==null?0.00:vacationAccrualEmployee.getWorkedHours());
		vacationAccrualEmployee.setVacationAccrued(vacationAccrualEmployee.getVacationAccrued()==null?0.00:vacationAccrualEmployee.getVacationAccrued());
		vacationAccrualEmployee.setVacationTaken(vacationAccrualEmployee.getVacationTaken()==null?0.00:vacationAccrualEmployee.getVacationTaken());
		vacationAccrualEmployee.setLastPaysheetId(vacationAccrualEmployee.getLastPaysheetId()==null? BigDecimal.ZERO:vacationAccrualEmployee.getLastPaysheetId());
		vacationAccrualEmployee.setIsEligible(vacationAccrualEmployee.getIsEligible()==null?0:vacationAccrualEmployee.getIsEligible());
		vacationAccrualEmployee.setIsDeleted(vacationAccrualEmployee.getIsDeleted()==null?0:vacationAccrualEmployee.getIsDeleted());
		vacationAccrualEmployee.setIsEligible(vacationAccrualEmployee.getIsEligible()==null?0:vacationAccrualEmployee.getIsEligible());
		vacationAccrualEmployee.setUpdatedOn(new Date());
		return vacationAccrualDao.saveVacationAccrualEmployee(vacationAccrualEmployee);
	}

	@Override
	public VacationAccrualDto getVacationEmployeeDetails(Integer clientId) {
		logger.info("VacationAccrualServiceImpl -> getVacationEmployeeDetails ClientId : "+clientId);
		VacationAccrualDto vacationAccrualDto = new VacationAccrualDto();
		vacationAccrualDto  = vacationAccrualDao.getVacationEmployeeDetails(clientId);
		return vacationAccrualDto;
	}
}