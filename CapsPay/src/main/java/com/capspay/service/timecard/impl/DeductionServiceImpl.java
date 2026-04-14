package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.TimecardIoService;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Map;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.DeductionDao;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.combo.W2CodeTypeDto;
import com.capspay.dto.timecard.ModifiedTimecardTrackingKeysDto;
import com.capspay.dto.timecard.TimecardDeductionTrackingKeysDto;
import com.capspay.dto.timecard.TimecardExpenseTrackingKeysDto;
import com.capspay.dto.timecard.TimecardTrackingKeysDto;
import com.capspay.model.batch.TimecardDeduction;
import com.capspay.model.eor.BillingDeduction;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.timecard.DeductionService;
import com.google.gson.Gson;

@Service(value = "deductionService")
@Transactional
public class DeductionServiceImpl extends ConcurrencyControllServiceUtility implements DeductionService {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionServiceImpl.class);

	@Autowired
	private DeductionDao deductionDao;
	
	@Autowired
	private CrewTimecardDao crewTimecardDao;

	@Autowired
	FringeService fringeService;

	@Autowired
	private TimecardIoService timecardIoService;

	@Override
	public List<TimecardDeductionDto> getTimecardDeductionList(Long timecardHeaderId) throws Exception {
		logger.info("DeductionServiceImpl -> getTimecardDeductionList");
		List<TimecardDeductionDto> deductionDtoList = new ArrayList<TimecardDeductionDto>();
		try {
			deductionDtoList = deductionDao.getTimecardDeductionList(timecardHeaderId);		
			return deductionDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public TimecardDeductionDto saveOrUpdateTimecardDeduction(TimecardDeductionDto timecardDeductionDto) throws Exception {				
		return saveOrUpdateTimecardDeduction(timecardDeductionDto, false);
	}
	
	@Override
	public void saveOrUpdateBillingDeduction(BillingDeduction billingDeduction) {
		logger.info("DeductionServiceImpl -> saveOrUpdateBillingDeduction");
		deductionDao.saveOrUpdateBillingDeduction(billingDeduction);
	}
	
	public void setDeductionDao(DeductionDao deductionDao) {
		this.deductionDao = deductionDao;
	}

	@Override
	public TimecardDeductionDto saveOrUpdateTimecardDeduction(TimecardDeductionDto timecardDeductionDto,
			boolean skipConcurrencyCheck) throws Exception {
		logger.info("DeductionServiceImpl -> saveOrUpdateTimecardDeduction");
		
		TimecardDeduction timecardDeduction = new TimecardDeduction();
		//Concurrency check
		if (timecardDeductionDto.getTimecardDeductionId() != null && timecardDeductionDto.getTimecardDeductionId() > 0) {
			timecardDeduction = getEntityById(TimecardDeduction.class, timecardDeductionDto.getTimecardDeductionId());
			if (!skipConcurrencyCheck) {
				checkConcurrencyControl(timecardDeduction.getUpdateCount(), timecardDeductionDto.getUpdateCount());
			} else {
				timecardDeductionDto.setUpdateCount(timecardDeduction.getUpdateCount());
			}
		}
		//Notes validation check
		String notes=CommonUtil.nullCheck(timecardDeductionDto.getNote());
		if(notes.length()>255){
			throw new Exception("Notes length should not exceed 255 characters");
		}
		
		if (timecardDeductionDto.getCalculatedOn().equalsIgnoreCase("F")) {
			timecardDeduction.setAmount(timecardDeductionDto.getCalculateRate());
			if(CommonUtil.nullCheck(timecardDeductionDto.getAmountCalculatedOn()).compareTo(BigDecimal.ZERO)<=0 && CommonUtil.nullCheck(timecardDeduction.getAmountCalculatedOn()).compareTo(BigDecimal.ZERO)>0){
				timecardDeductionDto.setAmountCalculatedOn(CommonUtil.nullCheck(timecardDeduction.getAmountCalculatedOn()));
			}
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
		
		
		if ((timecardDeductionDto.getEorEmployeeDeductionId() != null && timecardDeductionDto.getEorEmployeeDeductionId() > 0) || (timecardDeductionDto.getContractUnionDeductionId() != null && timecardDeductionDto.getContractUnionDeductionId() > 0)) {
			timecardDeduction.setIsOneTimeDeduction(0);
		} else {
			timecardDeduction.setIsOneTimeDeduction(1);
		}
		timecardDeduction.setIsZeroNet(timecardDeductionDto.getIsZeroNetCheck());
		timecardDeduction.setIsNotTaken(timecardDeductionDto.getIsNotTaken());
		timecardDeduction.setDeleted(timecardDeductionDto.getDeleted());
		
		timecardDeduction.setTk1Value(StringUtils.isBlank(timecardDeduction.getTk1Value()) ? null : timecardDeduction.getTk1Value());
		timecardDeduction.setTk2Value(StringUtils.isBlank(timecardDeduction.getTk2Value()) ? null : timecardDeduction.getTk2Value());
		timecardDeduction.setTk3Value(StringUtils.isBlank(timecardDeduction.getTk3Value()) ? null : timecardDeduction.getTk3Value());
		timecardDeduction.setTk4Value(StringUtils.isBlank(timecardDeduction.getTk4Value()) ? null : timecardDeduction.getTk4Value());
		timecardDeduction.setTk5Value(StringUtils.isBlank(timecardDeduction.getTk5Value()) ? null : timecardDeduction.getTk5Value());
		timecardDeduction.setTk6Value(StringUtils.isBlank(timecardDeduction.getTk6Value()) ? null : timecardDeduction.getTk6Value());
		timecardDeduction.setTk7Value(StringUtils.isBlank(timecardDeduction.getTk7Value()) ? null : timecardDeduction.getTk7Value());
		timecardDeduction.setTk8Value(StringUtils.isBlank(timecardDeduction.getTk8Value()) ? null : timecardDeduction.getTk8Value());
		timecardDeduction.setTk9Value(StringUtils.isBlank(timecardDeduction.getTk9Value()) ? null : timecardDeduction.getTk9Value());
		timecardDeduction.setTk10Value(StringUtils.isBlank(timecardDeduction.getTk10Value()) ? null : timecardDeduction.getTk10Value());
		
		if (timecardDeduction.getBatchDeductionId() == null || timecardDeduction.getBatchDeductionId() == 0) {
			timecardDeduction.setBatchDeductionId(null);
		}
		
		if (timecardDeduction.getContractUnionDeductionId() == null || timecardDeduction.getContractUnionDeductionId() == 0) {
			timecardDeduction.setContractUnionDeductionId(null);
		}
		
		if (timecardDeduction.getEorEmployeeDeductionId() == null || timecardDeduction.getEorEmployeeDeductionId() == 0) {
			timecardDeduction.setEorEmployeeDeductionId(null);
		}
		if (timecardDeduction.getVendorId() == null || timecardDeduction.getVendorId() == 0) {
			timecardDeduction.setVendorId(null);
		}
		if (timecardDeduction.getClientProductionJobNumberId() == null || timecardDeduction.getClientProductionJobNumberId() == 0) {
			timecardDeduction.setClientProductionJobNumberId(null);
		}
		timecardDeduction.setUpdateDatetime(new Date());
		timecardDeduction = deductionDao.saveOrUpdateTimecardDeduction(timecardDeduction);

		BeanUtils.copyProperties(timecardDeduction, timecardDeductionDto);
		// Calculating fringes for 401K deductions
			//verifyNegativeAdjustment
		Integer isNegativeAdjustment = deductionDao.verifyNegativeAdjustment(timecardDeductionDto.getTimecardHeaderId());
		if(CommonUtil.nullCheck(isNegativeAdjustment) == 0)
		{
		Integer result = fringeService.calculateTimeCardFringes(timecardDeductionDto.getTimecardHeaderId(), timecardDeductionDto.getUpdateUser(), true, true);
		if(CommonUtil.nullCheck(result) >= 0) timecardIoService.updatePayCodes(timecardDeductionDto.getTimecardHeaderId(), timecardDeductionDto.getBatchId());
		}
		return timecardDeductionDto;
	}
	
	@Override
	public List<W2CodeTypeDto> getW2CodeTypeDtoList() {
		logger.info("DeductionServiceImpl -> getW2CodeTypeDtoList");
		return deductionDao.getW2CodeTypeDtoList();
	}
	
	@Override
	public String saveModifiedTkValues(String params) {
		String currentTkJson = params;
		ObjectMapper mapper = new ObjectMapper();
		String previousTkJson = null;
		Integer fieldChanged  = null;
		try {
			TimecardDeductionTrackingKeysDto timecardTrackingKeys = mapper.readValue(params , TimecardDeductionTrackingKeysDto.class);
			Long timecardHeaderId = timecardTrackingKeys.getTimecardHeaderId();
			List<ModifiedTimecardTrackingKeysDto> trackingKeys = crewTimecardDao.getTimecardTrackingKeys(timecardHeaderId,"Deduction");
			if(trackingKeys != null) {
				previousTkJson = mapper.writeValueAsString(trackingKeys);
			}

			if(crewTimecardDao.getTimecardModifiedTkId(timecardTrackingKeys.getTimecardHeaderId(),"Deduction") != null){
				fieldChanged = crewTimecardDao.updateTimecardModifiedTk(timecardTrackingKeys.getTimecardHeaderId(), currentTkJson, previousTkJson, timecardTrackingKeys.getUserId(), "Deduction");
			} else {
				fieldChanged = crewTimecardDao.insertTimecardModifiedTk(timecardTrackingKeys.getTimecardHeaderId(), currentTkJson, previousTkJson, timecardTrackingKeys.getUserId(), "Deduction");
			}
			if(fieldChanged == 1) {
				crewTimecardDao.updateTrackingKeys(timecardTrackingKeys.getTimecardHeaderId());
			}else {
				return "Fail";
			}
			return "Success";
		}catch(Exception e) {
			logger.info("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.info("Exception in Class : "+e.getStackTrace()[0].getClassName()+" and Method : "+e.getStackTrace()[0].getMethodName()+" : "+e.getMessage());
			return "Fail";
		}
	}

	public List<Map<String, Object>> getDeductionsTypes(String deduction,String calcBy) throws Exception{
		logger.info("DeductionServiceImpl -> getDeductionsTypes deduction : "+deduction + " calcBy : " + calcBy);
		return deductionDao.getDeductionsTypes(deduction,calcBy);
	}
}
