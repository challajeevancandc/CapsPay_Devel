package com.capspay.service.setup.impl;

import com.capspay.utils.CommonUtil;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.FeeTypeDao;
import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.dto.setup.FeeTypeDto;
import com.capspay.dto.setup.FeeWorkersCompensationDto;
import com.capspay.model.setup.FeeType;
import com.capspay.model.setup.FeeWorkersCompensation;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.FeeTypeService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

/**
 * 
 * @author svangara
 * 
 */
@Service(value = "feeTypeService")
@Transactional
public class FeeTypeServiceImpl extends ConcurrencyControllServiceUtility implements FeeTypeService {

	private static final Logger logger = LoggerFactory.getLogger(FeeTypeServiceImpl.class);

	@Autowired
	FeeTypeDao feeTypeDao;

	@Override
	public List<FeeTypeDto> getFeeTypeList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception {
		logger.info("FeeTypeServiceImpl -> getFeeTypeList");
		try {
			if ((sortColumn == null) || (sortColumn.length() < 1)) {
				sortColumn = "FeeType";
			}
			if ((sortDirection == null) || (sortDirection.length() < 1)) {
				sortDirection = "ASC";
			}

			String orderCols = null;
			if ("FeeType".equalsIgnoreCase(sortColumn)) {
				orderCols = "t1.FEE_TYPE " + sortDirection;
			} else {
				if ("Description".equalsIgnoreCase(sortColumn)) {
					orderCols = "t1.DESCRIPTION " + sortDirection + ", t1.FEE_TYPE";
				} else if ("Rate".equalsIgnoreCase(sortColumn)) {
					orderCols = "t1.RATE " + sortDirection + ", t1.FEE_TYPE";
				} else if ("OverheadType".equalsIgnoreCase(sortColumn)) {
					orderCols = "t4.OVERHEAD_TYPE " + sortDirection
							+ ", t1.FEE_TYPE";
				} else if ("Ratetype".equalsIgnoreCase(sortColumn)) {
					orderCols = "t1.RATETYPE " + sortDirection + ", t1.FEE_TYPE";
				} else {
					orderCols = "t1.FEE_TYPE " + sortDirection;
				}
			}
			
			StringBuilder filterParams = getFilterParams(filter);
			return feeTypeDao.getFeeTypeList(page, startIndex, pageSize, orderCols.toString(), filterParams.toString());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public Integer getTotalFeeType(String filter) throws Exception {
		logger.info("FeeTypeServiceImpl -> getTotalFeeType");
		try {
			StringBuilder filterParams = getFilterParams(filter);
			return feeTypeDao.getTotalFeeType(filterParams.toString());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public FeeTypeDto saveOrUpdateFeeType(FeeTypeDto feeTypeDto) throws Exception {
		logger.info("FeeTypeServiceImpl -> saveOrUpdateFeeType feeTypeId:" +feeTypeDto.getFeeTypeId());

		try {
			FeeType feeType = new FeeType();
			
			//Concurrency COntrol
			if (feeTypeDto.getFeeTypeId() != null && feeTypeDto.getFeeTypeId() > 0) {
				feeType = getEntityById(FeeType.class, feeTypeDto.getFeeTypeId());
				checkConcurrencyControl(feeType.getUpdateCount(), feeTypeDto.getUpdateCount());
			}
			if (feeTypeDto.getNotBeforePayDate() == null || feeTypeDto.getNotBeforePayDate().equals(ApplicationConstants.EMPTY_STRING)) {
				feeTypeDto.setNotBeforePayDate(null);
			}
			
			//handle null while saving data for per paycheck
			feeTypeDto.setIsCalculateOnNonTaxableGross(CommonUtil.nullCheck(feeTypeDto.getIsCalculateOnNonTaxableGross()));
			feeTypeDto.setIsCalculateOnTaxableGross(CommonUtil.nullCheck(feeTypeDto.getIsCalculateOnTaxableGross()));
			feeTypeDto.setIsCalculateOnNonTaxableExpenses(CommonUtil.nullCheck(feeTypeDto.getIsCalculateOnNonTaxableExpenses()));
			feeTypeDto.setIsCalculateOnTaxableExpenses(CommonUtil.nullCheck(feeTypeDto.getIsCalculateOnTaxableExpenses()));

			//Save/Update/Delete Fee type
			BeanUtils.copyProperties(feeTypeDto, feeType);
			if (feeType.getFeeTypeId() == null || feeType.getFeeTypeId() < 1) {
				feeType.setFeeTypeId(null);
				feeType.setUpdateCount(0);
				feeType.setCreateDatetime(new Date());
			} else {
				feeType.setUpdateCount(feeTypeDto.getUpdateCount() + 1);
				feeTypeDao.deleteAllFeeWorkersCompensations(feeTypeDto.getFeeTypeId());
			}
			if (feeType.getContractId() == null || feeType.getContractId() == 0) {
				feeType.setContractId(null);
			}
			if (feeType.getAccountId() == null || feeType.getAccountId() == 0) {
				feeType.setAccountId(null);
			}
			if (feeType.getCostCodeOverheadTypeId() == null || feeType.getCostCodeOverheadTypeId() == 0) {
				feeType.setCostCodeOverheadTypeId(null);
			}
			if (feeType.getOverheadTypeId() == null || feeType.getOverheadTypeId() == 0) {
				feeType.setOverheadTypeId(null);
			}
			if (feeType.getUploadFilesOverheadTypeId() == null || feeType.getUploadFilesOverheadTypeId() == 0) {
				feeType.setUploadFilesOverheadTypeId(null);
			}
			if (feeType.getUnionLocalId() == null || feeType.getUnionLocalId() == 0) {
				feeType.setUnionLocalId(null);
			}
			if (feeType.getDebitGLAccountId() == null || feeType.getDebitGLAccountId() == 0) {
				feeType.setDebitGLAccountId(null);
			}
			if (feeType.getCreditGLAccountId() == null || feeType.getCreditGLAccountId() == 0) {
				feeType.setCreditGLAccountId(null);
			}
			if (feeType.getRebateDebitGLAccountId() == null || feeType.getRebateDebitGLAccountId() == 0) {
				feeType.setRebateDebitGLAccountId(null);
			}
			if (feeType.getRebateCreditGLAccountId() == null || feeType.getRebateCreditGLAccountId() == 0) {
				feeType.setRebateCreditGLAccountId(null);
			}

			feeType.setIsBasedOnLocation(0);
			feeType.setIsReplaceBillingTaxes(0);
			feeType.setIsGlBreakdown(0);
			feeType.setUpdateDatetime(new Date());
			feeType.setIsSendToAP(CommonUtil.nullCheck(feeType.getIsSendToAP()));
			feeType.setIsSendToAR(CommonUtil.nullCheck(feeType.getIsSendToAR()));
			feeType = this.feeTypeDao.saveOrUpdateFeeType(feeType);

			BeanUtils.copyProperties(feeType, feeTypeDto);
			// Save fee Workers Compensation 
			if (feeTypeDto.getIsBasedOnWorkersCompensationType() == 1) {
				
				if (feeTypeDto.getFeeWorkersCompensationDtoList() != null && !feeTypeDto.getFeeWorkersCompensationDtoList().isEmpty()) {
					List<FeeWorkersCompensationDto> workersCompensationDtoList = new ArrayList<FeeWorkersCompensationDto>();
					for (FeeWorkersCompensationDto workersCompensationDto : feeTypeDto.getFeeWorkersCompensationDtoList()) {
						FeeWorkersCompensation workersCompensation = new FeeWorkersCompensation();
						
						if (workersCompensationDto.getFeeTypeId() == null || workersCompensationDto.getFeeTypeId() < 1) {
							workersCompensationDto.setFeeTypeId(feeType.getFeeTypeId());
						}
						if (workersCompensationDto.getClientId() == null || workersCompensationDto.getClientId() == 0) {
							workersCompensationDto.setClientId(null);
						}
						if (workersCompensationDto.getEorId() == null || workersCompensationDto.getEorId() == 0) {
							workersCompensationDto.setEorId(null);
						}
						BeanUtils.copyProperties(workersCompensationDto, workersCompensation);
						workersCompensation.setUpdateCount(0);
						workersCompensation.setCreateDatetime(new Date());
						workersCompensation.setUpdateDatetime(new Date());
						workersCompensation.setUpdateUser(feeType.getUpdateUser());

						workersCompensation = feeTypeDao.saveFeeWorkersCompensation(workersCompensation);
						BeanUtils.copyProperties(workersCompensation, workersCompensationDto);
						workersCompensationDtoList.add(workersCompensationDto);
					}
					feeTypeDto.setFeeWorkersCompensationDtoList(workersCompensationDtoList);
				}
			}
			return feeTypeDto;
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	@Override
	public List<FeeTypeComboDto> getFeeTypeComboList(String feeType, Integer feeTypeId, Integer isGlBreakdown, Integer isBatchFee) throws Exception {
		logger.info("FeeTypeServiceImpl -> getFeeTypeComboList");
		List<FeeTypeComboDto> feeTypeComboList = new ArrayList<FeeTypeComboDto>();
		try {
			if (feeType == null) {
				feeType = "%";
			}
			isGlBreakdown = 0;
			feeTypeComboList = feeTypeDao.getFeeTypeComboList(feeType, feeTypeId, isGlBreakdown, isBatchFee);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return feeTypeComboList;
	}

	@Override
	public List<FeeWorkersCompensationDto> getFeeWcCompList(Integer feeTypeId) throws Exception {
		logger.info("FeeTypeServiceImpl -> getFeeWcCompList");
		try {
			return feeTypeDao.getFeeWcCompList(feeTypeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	private StringBuilder getFilterParams(String filterParam) {
		StringBuilder filterParams = new StringBuilder();
		
		if (filterParam != null && !filterParam.isEmpty()) {
			
			List<Filter> filterList  = JsonUtil.getJsonFilterObject(filterParam);
			
			for (Filter filter : filterList) {
				if ("feeType".equals(filter.getProperty())) {
					filterParams.append(" AND t1.fee_type LIKE '%" + filter.getValue() + "%'");	
				} else if ("description".equals(filter.getProperty())) {
					filterParams.append(" AND t1.description LIKE '%" + filter.getValue() + "%'");	
				}
			}
		} else {
			filterParams.append(" AND 1 = 1 ");	
		}
		
		return filterParams;
	}
	
	public void setFeeTypeDao(FeeTypeDao feeTypeDao) {
		this.feeTypeDao = feeTypeDao;
	}

}
