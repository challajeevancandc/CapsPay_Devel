package com.capspay.service.system.impl;


import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import com.capspay.model.common.State;
import com.capspay.model.system.Location;
import com.capspay.model.system.TaxStates;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.system.TaxStatesDao;
import com.capspay.dto.eor.TaxPaymentDto;
import com.capspay.dto.system.TaxStatesDto;
import com.capspay.service.common.ConcurrencyControllServiceUtility;


import com.capspay.service.system.TaxStatesService;
@Service(value = "TaxStatesService")
@Transactional
public class TaxStatesServiceImpl extends ConcurrencyControllServiceUtility implements TaxStatesService {
	private static final Logger logger = LoggerFactory.getLogger(TaxStatesServiceImpl.class);

	@Autowired
	TaxStatesDao taxStateDao;
	
	@Autowired
	CommonDao commonDao;



	@Override
	@Transactional(readOnly = true)
	public List<TaxStatesDto> getAllTaxStatesValues() throws Exception {
		try {
			List<TaxStatesDto> taxStateList = taxStateDao.getAllTaxStatesValues();
			return taxStateList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public List<TaxStatesDto> saveOrUpdateTaxState(List<TaxStatesDto> taxStateDtoList) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		List<TaxStatesDto> savedTaxStatesList = new ArrayList<TaxStatesDto>(); 
		try {
			State taxState = new State();
			for(TaxStatesDto taxStateDto :taxStateDtoList) {
			if (taxStateDto.getTaxStateId() != null && taxStateDto.getTaxStateId() > 0) {
				taxState = getEntityById(State.class, taxStateDto.getTaxStateId());
			}
			taxState.setUpdateDateTime(new Date());
			taxState.setIsNondiscretionary(taxStateDto.getIsNondiscretionary());
			taxState.setIsAffectsMpRule(taxStateDto.getIsAffectsMpRule());
			taxState.setIsAffectsOtRule(taxStateDto.getIsAffectsOtRule());
			taxState.setUpdateUser(taxStateDto.getUpdateUser());
			taxState = taxStateDao.saveOrUpdateTaxState(taxState);
			BeanUtils.copyProperties(taxState, taxStateDto);
			savedTaxStatesList.add(taxStateDto);
			}
			return savedTaxStatesList;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName,"Exception", "Exception Message : "+e.getMessage(), taxStateDtoList.get(0).getUpdateUser().toString());
			throw e;
		}
	}



}
