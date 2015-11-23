package com.capspay.service.setup.impl;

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

/**
 * This service class performs CRUD operation for the cf_fee_type(setup FeeType)
 * table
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

	/**
	 * get all FeeType values from database and assign it to list of FeeType
	 * dtos.
	 * @throws Exception 
	 */
	@Override
	public List<FeeTypeDto> getFeeTypeList(Integer page,Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception {
		logger.info("FeeTypeServiceImpl -> getFeeTypeList");
		try {
			return feeTypeDao.getFeeTypeList(page, startIndex, pageSize, sortColumn, sortDirection, filter);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * method to get total count of FeeType
	 * @throws Exception 
	 */
	@Override
	public Long getTotalFeeType(String filter) throws Exception {
		logger.info("FeeTypeServiceImpl -> getTotalFeeType");
		try {
			return feeTypeDao.getTotalFeeType(filter);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * adding/updating setup FeeType values to database.
	 * @throws Exception 
	 */

	@Override
	public FeeTypeDto saveOrUpdateFeeType(FeeTypeDto feeTypeDto) throws Exception {
		logger.info("FeeTypeServiceImpl -> saveOrUpdateFeeType");
		
		try {
			FeeType feeType = new FeeType();
			if (feeTypeDto.getFeeTypeId() != null && feeTypeDto.getFeeTypeId() > 0) {
				feeType = getEntityById(FeeType.class, feeTypeDto.getFeeTypeId());
				checkConcurrencyControl(feeType.getUpdateCount(), feeTypeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(feeTypeDto, feeType);
			if (feeType.getFeeTypeId() == null || feeType.getFeeTypeId() < 1) {
				feeType.setFeeTypeId(null);
				feeType.setUpdateCount(0);
				feeType.setCreateDatetime(new Date());
			} else {
				feeType.setUpdateCount(feeTypeDto.getUpdateCount() + 1);
				feeTypeDao.deleteAllFeeWorkersCompensations(feeTypeDto.getFeeTypeId());
			}
			feeType.setIsBasedOnLocation(0);
			feeType.setIsReplaceBillingTaxes(0);
			feeType.setIsGlBreakdown(0);
			feeType.setUpdateDatetime(new Date());
			feeType = this.feeTypeDao.saveOrUpdateFeeType(feeType);

			BeanUtils.copyProperties(feeType, feeTypeDto);
			if (feeTypeDto.getIsBasedOnWorkersCompensationType() == 1) {
				if (feeTypeDto.getFeeWorkersCompensationDtoList() != null && !feeTypeDto.getFeeWorkersCompensationDtoList().isEmpty()) {
					List<FeeWorkersCompensationDto> workersCompensationDtoList = new ArrayList<FeeWorkersCompensationDto>();
					for (FeeWorkersCompensationDto workersCompensationDto : feeTypeDto.getFeeWorkersCompensationDtoList()) {
						FeeWorkersCompensation workersCompensation = new FeeWorkersCompensation();
						if (workersCompensationDto.getFeeTypeId() == null || workersCompensationDto.getFeeTypeId() < 1) {
							workersCompensationDto.setFeeTypeId(feeType.getFeeTypeId());
						}
						BeanUtils.copyProperties(workersCompensationDto, workersCompensation);
						workersCompensation.setUpdateCount(0);
						workersCompensation.setCreateDatetime(new Date());
						workersCompensation.setUpdateDatetime(new Date());
						workersCompensation = feeTypeDao.saveFeeWorkersCompensation(workersCompensation);
						BeanUtils.copyProperties(workersCompensation, workersCompensationDto);
						workersCompensationDtoList.add(workersCompensationDto);
					}
					feeTypeDto.setFeeWorkersCompensationDtoList(workersCompensationDtoList);
				}
			}
			return feeTypeDto;
		} catch (BeansException e) {
			e.printStackTrace();
			throw e;
		}

	}

	/**
	 * to get the all FeeType Combo list
	 * 
	 * @author svangara
	 */

	@Override
	public List<FeeTypeComboDto> getFeeTypeComboList(String feeType, Long feeTypeId, Integer isGlBreakdown) throws Exception {
		logger.info("LocationServiceImpl -> getFeeTypeComboList");
		List<FeeTypeComboDto> feeTypeComboList = new ArrayList<FeeTypeComboDto>();
		try {
			if (feeType == null) {
				feeType = "%";
			}
			isGlBreakdown = 0;
			feeTypeComboList = feeTypeDao.getFeeTypeComboList(feeType, feeTypeId, isGlBreakdown);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return feeTypeComboList;
	}
	
	@Override
	public List<FeeWorkersCompensationDto> getFeeWcCompList(Long feeTypeId) throws Exception {
		logger.info("LocationServiceImpl -> getFeeWcCompList");
		try {
			return feeTypeDao.getFeeWcCompList(feeTypeId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setFeeTypeDao(FeeTypeDao feeTypeDao) {
		this.feeTypeDao = feeTypeDao;
	}

	
	
}
