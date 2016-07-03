package com.capspay.service.timecard.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.DeductionDao;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.model.batch.TimecardDeduction;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.timecard.DeductionService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "deductionService")
@Transactional
public class DeductionServiceImpl extends ConcurrencyControllServiceUtility implements DeductionService {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionServiceImpl.class);

	@Autowired
	private DeductionDao deductionDao;

	@Override
	public List<TimecardDeductionDto> getTimecardDeductionList(Long timecardHeaderId) throws Exception {
		logger.info("DeductionServiceImpl -> getTimecardDeductionList");
		List<TimecardDeductionDto> deductionDtoList = new ArrayList<TimecardDeductionDto>();
		try {
			deductionDtoList = deductionDao.getTimecardDeductionList(timecardHeaderId);		
			return deductionDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<DeductionTypeComboDto> getTimecardDeductionTypeComboList(String deductionTypeSearch, Integer isBillableDeduction) throws Exception {
		logger.info("DeductionServiceImpl -> getTimecardDeductionTypeComboList");
		List<DeductionTypeComboDto> deductionTypeDtoList = new ArrayList<DeductionTypeComboDto>();
		try {
			deductionTypeDtoList = deductionDao.getTimecardDeductionTypeComboList(deductionTypeSearch, isBillableDeduction);		
			return deductionTypeDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public TimecardDeductionDto saveOrUpdateTimecardDeduction(TimecardDeductionDto timecardDeductionDto) throws Exception {
		logger.info("DeductionServiceImpl -> saveOrUpdateTimecardDeduction");
		
		TimecardDeduction timecardDeduction = new TimecardDeduction();
		//Concurrency check
		if (timecardDeductionDto.getTimecardDeductionId() != null && timecardDeductionDto.getTimecardDeductionId() > 0) {
			timecardDeduction = getEntityById(TimecardDeduction.class, timecardDeductionDto.getTimecardDeductionId());
			checkConcurrencyControl(timecardDeduction.getUpdateCount(), timecardDeductionDto.getUpdateCount());
		}
		
		// Save or Update deduction
		BeanUtils.copyProperties(timecardDeductionDto, timecardDeduction);
		if (timecardDeduction.getTimecardDeductionId() == null || timecardDeduction.getTimecardDeductionId() < 1) {
			timecardDeduction.setTimecardDeductionId(null);
			timecardDeduction.setUpdateCount(0);
			timecardDeduction.setCreateDatetime(new Date());
		} else {
			timecardDeduction.setUpdateCount(timecardDeductionDto.getUpdateCount() + 1);
		}
		
		if (timecardDeductionDto.getCalculatedOn().equalsIgnoreCase("F")) {
			timecardDeduction.setAmount(timecardDeductionDto.getCalculateRate());
		}
		if ((timecardDeductionDto.getEorEmployeeDeductionId() != null && timecardDeductionDto.getEorEmployeeDeductionId() > 0) || (timecardDeductionDto.getContractUnionDeductionId() != null && timecardDeductionDto.getContractUnionDeductionId() > 0)) {
			timecardDeduction.setIsOneTimeDeduction(0);
		} else {
			timecardDeduction.setIsOneTimeDeduction(1);
		}
		timecardDeduction.setIsZeroNet(timecardDeductionDto.getIsZeroNetCheck() == 1 ? 1 : 0);
		timecardDeduction.setIsNotTaken(timecardDeductionDto.getIsNotTaken() == 1 ? 1 : 0);
		timecardDeduction.setDeleted(timecardDeductionDto.getDeleted() == 1 ? 1 : 0);
		timecardDeduction.setTk1Value(timecardDeduction.getTk1Value() == null || timecardDeduction.getTk1Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDeduction.getTk1Value());
		timecardDeduction.setTk2Value(timecardDeduction.getTk2Value() == null || timecardDeduction.getTk2Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDeduction.getTk2Value());
		timecardDeduction.setTk3Value(timecardDeduction.getTk3Value() == null || timecardDeduction.getTk3Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDeduction.getTk3Value());
		timecardDeduction.setTk4Value(timecardDeduction.getTk4Value() == null || timecardDeduction.getTk4Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDeduction.getTk4Value());
		timecardDeduction.setTk5Value(timecardDeduction.getTk5Value() == null || timecardDeduction.getTk5Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDeduction.getTk5Value());
		timecardDeduction.setTk6Value(timecardDeduction.getTk6Value() == null || timecardDeduction.getTk6Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDeduction.getTk6Value());
		timecardDeduction.setTk7Value(timecardDeduction.getTk7Value() == null || timecardDeduction.getTk7Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDeduction.getTk7Value());
		timecardDeduction.setTk8Value(timecardDeduction.getTk8Value() == null || timecardDeduction.getTk8Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDeduction.getTk8Value());
		timecardDeduction.setTk9Value(timecardDeduction.getTk9Value() == null || timecardDeduction.getTk9Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDeduction.getTk9Value());
		timecardDeduction.setTk10Value(timecardDeduction.getTk10Value() == null || timecardDeduction.getTk10Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDeduction.getTk10Value());
		timecardDeduction.setBatchDeductionId(timecardDeduction.getBatchDeductionId() == null || timecardDeduction.getBatchDeductionId() == 0 ? null : timecardDeduction.getBatchDeductionId());
		timecardDeduction.setContractUnionDeductionId(timecardDeduction.getContractUnionDeductionId() == null || timecardDeduction.getContractUnionDeductionId() == 0 ? null : timecardDeduction.getContractUnionDeductionId());
		timecardDeduction.setEorEmployeeDeductionId(timecardDeductionDto.getEorEmployeeDeductionId() == null || timecardDeductionDto.getEorEmployeeDeductionId() == 0 ? null :timecardDeductionDto.getEorEmployeeDeductionId());
		timecardDeduction.setUpdateDatetime(new Date());
		timecardDeduction = deductionDao.saveOrUpdateTimecardDeduction(timecardDeduction);
		
		BeanUtils.copyProperties(timecardDeduction, timecardDeductionDto);
		return timecardDeductionDto;
	}
	
	public void setDeductionDao(DeductionDao deductionDao) {
		this.deductionDao = deductionDao;
	}
}
