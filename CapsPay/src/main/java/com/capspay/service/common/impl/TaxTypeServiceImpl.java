package com.capspay.service.common.impl;

import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.TaxTypeDao;
import com.capspay.dto.common.TaxTypeDto;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.common.TaxTypeService;

/**
 * @author svangara
 *
 */
@Service(value = "taxTypeService")
@Transactional
public class TaxTypeServiceImpl extends ConcurrencyControllServiceUtility implements TaxTypeService {

	private static final Logger logger = LoggerFactory.getLogger(TaxTypeServiceImpl.class);
	
	@Autowired
	private TaxTypeDao taxTypeDao;

	@Override
	public List<TaxTypeDto> getTaxTypeComboList() throws Exception {
		logger.info("TaxTypeServiceImpl -> getTaxTypeComboList");
		try {
			return this.taxTypeDao.getTaxTypeComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<TaxTypeDto> getTaxTypeSearchList(String paramType, String paramValue, Integer isFederal, Integer isEmployer, String state, Integer isState, Integer isLocal, Integer excludeBilling, Integer excludeEor) throws Exception {
		logger.info("TaxTypeServiceImpl -> getTaxTypeSearchList");
		try {
			return this.taxTypeDao.getTaxTypeSearchList(paramType, paramValue, isFederal, isEmployer, state, isState, isLocal, excludeBilling, excludeEor);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setTaxTypeDao(TaxTypeDao taxTypeDao) {
		this.taxTypeDao = taxTypeDao;
	}
	
}
