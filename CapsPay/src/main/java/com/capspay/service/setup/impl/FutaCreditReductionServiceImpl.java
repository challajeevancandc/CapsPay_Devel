package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import com.capspay.dto.setup.FutaCreditReductionBCRDto;
import com.capspay.model.setup.FutaCreditReductionBCRBilling;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.FutaCreditReductionDao;
import com.capspay.dto.setup.FutaCreditReductionDto;
import com.capspay.model.setup.FutaCreditReduction;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.FutaCreditReductionService;

/**
 * 
 * @author svangara
 * 
 */
@Service(value = "futaCreditReductionService")
@Transactional
public class FutaCreditReductionServiceImpl extends ConcurrencyControllServiceUtility implements FutaCreditReductionService {

	private static final Logger logger = LoggerFactory.getLogger(FutaCreditReductionServiceImpl.class);

	@Autowired
	FutaCreditReductionDao futaCreditReductionDao;

	@Override
	public List<FutaCreditReductionDto> getFutaCreditReductionList() throws Exception {
		logger.info("FutaCreditReductionServiceImpl -> getFutaCreditReductionList");
		try {
			List<FutaCreditReduction> futaCreditReductionList = futaCreditReductionDao.getFutaCreditReductionList();
			List<FutaCreditReductionDto> result = new ArrayList<FutaCreditReductionDto>();
			for (FutaCreditReduction futaCreditReduction : futaCreditReductionList) {
				FutaCreditReductionDto futaCreditReductionDto = new FutaCreditReductionDto();
				BeanUtils.copyProperties(futaCreditReduction, futaCreditReductionDto);
				result.add(futaCreditReductionDto);
			}
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public FutaCreditReductionDto saveOrUpdateFutaCreditReduction(FutaCreditReductionDto futaCreditReductionDto) throws Exception {
		logger.info("FutaCreditReductionServiceImpl -> saveOrUpdateFutaCreditReduction");
		try {
			FutaCreditReduction futaCreditReduction = new FutaCreditReduction();
			
			//Concurrency control FUTA Credit Reduction
			if (futaCreditReductionDto.getFutaCreditReductionBillingId() != null && futaCreditReductionDto.getFutaCreditReductionBillingId() > 0) {
				futaCreditReduction = getEntityById(FutaCreditReduction.class, futaCreditReductionDto.getFutaCreditReductionBillingId());
				checkConcurrencyControl(futaCreditReduction.getUpdateCount(), futaCreditReductionDto.getUpdateCount());
			}
			BeanUtils.copyProperties(futaCreditReductionDto, futaCreditReduction);
			
			//Save/Update/Delete FutaCreditReductionBilling
			if (futaCreditReduction.getFutaCreditReductionBillingId() == null || futaCreditReduction.getFutaCreditReductionBillingId() < 1) {
				futaCreditReduction.setFutaCreditReductionBillingId(null);
				futaCreditReduction.setUpdateCount(0);
				futaCreditReduction.setCreateDatetime(new Date());
			} else {
				futaCreditReduction.setUpdateCount(futaCreditReductionDto.getUpdateCount() + 1);
			}
			futaCreditReduction.setUpdateDatetime(new Date());
			futaCreditReduction = this.futaCreditReductionDao.saveOrUpdateFutaCreditReduction(futaCreditReduction);
			BeanUtils.copyProperties(futaCreditReduction,futaCreditReductionDto);
			return futaCreditReductionDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setFutaCreditReductionDao(FutaCreditReductionDao futaCreditReductionDao) {
		this.futaCreditReductionDao = futaCreditReductionDao;
	}

	@Override
	public List<FutaCreditReductionBCRDto> getFutaCreditReductionBCRBillingList() throws Exception {
		logger.info("FutaCreditReductionServiceImpl -> getFutaCreditReductionBCRBillingList");
		try {
			List<FutaCreditReductionBCRBilling> futaCreditReductionBCRList = futaCreditReductionDao.getFutaCreditReductionBCRBillingList();
			List<FutaCreditReductionBCRDto> result = new ArrayList<FutaCreditReductionBCRDto>();
			for (FutaCreditReductionBCRBilling futaCreditReductionBCR : futaCreditReductionBCRList) {
				FutaCreditReductionBCRDto futaCreditReductionBCRDto = new FutaCreditReductionBCRDto();
				BeanUtils.copyProperties(futaCreditReductionBCR, futaCreditReductionBCRDto);
				result.add(futaCreditReductionBCRDto);
			}
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+ ExceptionUtils.getStackTrace(e));
			throw e;
		}
	}

	@Override
	public FutaCreditReductionBCRDto saveOrUpdateFutaCreditReductionBCR(FutaCreditReductionBCRDto futaCreditReductionBCRDto) throws Exception {
		logger.info("FutaCreditReductionServiceImpl -> saveOrUpdateFutaCreditReductionBCR");
		try {
			FutaCreditReductionBCRBilling futaCreditReductionBCR = new FutaCreditReductionBCRBilling();

			//Concurrency control FUTA Credit Reduction BCR
			if (futaCreditReductionBCRDto.getFutaCreditReductionBCRBillingId() != null && futaCreditReductionBCRDto.getFutaCreditReductionBCRBillingId() > 0) {
				futaCreditReductionBCR = getEntityById(FutaCreditReductionBCRBilling.class, futaCreditReductionBCRDto.getFutaCreditReductionBCRBillingId());
				checkConcurrencyControl(futaCreditReductionBCR.getUpdateCount(), futaCreditReductionBCRDto.getUpdateCount());
			}
			BeanUtils.copyProperties(futaCreditReductionBCRDto, futaCreditReductionBCR);

			//Save/Update/Delete FutaCreditReductionBilling
			if (futaCreditReductionBCR.getFutaCreditReductionBCRBillingId() == null || futaCreditReductionBCR.getFutaCreditReductionBCRBillingId() < 1) {
				futaCreditReductionBCR.setFutaCreditReductionBCRBillingId(null);
				futaCreditReductionBCR.setUpdateCount(0);
				futaCreditReductionBCR.setDeleted(0);
				futaCreditReductionBCR.setCreateDatetime(new Date());
				futaCreditReductionBCR.setCreatedUser(futaCreditReductionBCRDto.getUpdateUser());
				futaCreditReductionBCR.setUpdateUser(null);
				futaCreditReductionBCR.setUpdateDatetime(null);
			} else {
				futaCreditReductionBCR.setUpdateDatetime(new Date());
				futaCreditReductionBCR.setUpdateCount(futaCreditReductionBCRDto.getUpdateCount() + 1);
			}
			futaCreditReductionBCR.setUpdateDatetime(new Date());
			futaCreditReductionBCR = this.futaCreditReductionDao.saveOrUpdateFutaCreditReductionBCR(futaCreditReductionBCR);
			BeanUtils.copyProperties(futaCreditReductionBCR,futaCreditReductionBCRDto);
			return futaCreditReductionBCRDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
}
