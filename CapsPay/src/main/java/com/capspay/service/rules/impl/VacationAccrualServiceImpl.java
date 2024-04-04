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

import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.List;


@Service
public class VacationAccrualServiceImpl extends ConcurrencyControllServiceUtility implements VacationAccrualService {

	private static final Logger logger = LoggerFactory.getLogger(VacationAccrualServiceImpl.class);
    @Autowired
	private VacationAccrualDao vacationAccrualDao;

	@Override
	@Transactional
	public List<VacationAccrual> saveVacationAccrual(List<VacationAccrual> vacationAccrual) {
		logger.info("InvoiceBalanceDaoImpl -> updateInvoiceBalance");
		List<VacationAccrual> result= Collections.checkedList(new ArrayList<>(), VacationAccrual.class);
		for(VacationAccrual accural:vacationAccrual){
			result.add(vacationAccrualDao.saveVacationAccrual(accural));
		}
		return result;
	}


	@Override
	public List<VacationAccrual> fetchVacationAccrual(Integer clientId) {
		return vacationAccrualDao.fetchVacationAccrual(clientId);
	}
}