package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.FeeTypeDao;
import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.dto.setup.FeeTypeDto;
import com.capspay.dto.setup.FeeWorkersCompensationDto;
import com.capspay.model.setup.FeeType;
import com.capspay.model.setup.FeeWorkersCompensation;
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
public class FeeTypeServiceImpl implements FeeTypeService {

	private static final Logger logger = LoggerFactory.getLogger(FeeTypeServiceImpl.class);

	@Autowired
	FeeTypeDao feeTypeDao;

	/**
	 * get all FeeType values from database and assign it to list of FeeType
	 * dtos.
	 */
	@Override
	public List<FeeTypeDto> getFeeTypeList(Integer page,
			Integer startIndex, Integer pageSize, String sortColumn,
			String sortDirection, String filter) {
		
		List<FeeType> feeTypeList = feeTypeDao.getFeeTypeList(page, startIndex, pageSize, sortColumn, sortDirection, filter);
		
		logger.info("FeeTypeServiceImpl -> getFeeTypeList");
		List<FeeTypeDto> result = new ArrayList<FeeTypeDto>();
		for (FeeType feeType : feeTypeList) {
			FeeTypeDto feeTypeDto = new FeeTypeDto();
			BeanUtils.copyProperties(feeType, feeTypeDto);
			
			if (feeType.getFeeWorkersCompensationsList() != null && !feeType.getFeeWorkersCompensationsList().isEmpty()) {
			
				List<FeeWorkersCompensationDto> workersCompensationDtos = new ArrayList<FeeWorkersCompensationDto>();
				
				for (FeeWorkersCompensation feeWorkersCompensation : feeType.getFeeWorkersCompensationsList()) {
					if (feeWorkersCompensation.getDeleted() == 0) {
						FeeWorkersCompensationDto feeWorkersCompensationDto = new FeeWorkersCompensationDto();
						BeanUtils.copyProperties(feeWorkersCompensation, feeWorkersCompensationDto);
						workersCompensationDtos.add(feeWorkersCompensationDto);
					}
				}
				feeTypeDto.setFeeWorkersCompensationDtoList(workersCompensationDtos);
			}
			result.add(feeTypeDto);
		}
		return result;
	}

	/**
	 * method to get total count of FeeType
	 */
	@Override
	public Long getTotalFeeType(String filter) {
		logger.info("FeeTypeServiceImpl -> getTotalFeeType");
		return feeTypeDao.getTotalFeeType(filter);
	}

	/**
	 * adding/updating setup FeeType values to database.
	 */

	@Override
	public FeeTypeDto saveOrUpdateFeeType(FeeTypeDto feeTypeDto) {
		logger.info("FeeTypeServiceImpl -> saveOrUpdateFeeType");
		FeeType feeType = new FeeType();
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
		
		if (feeTypeDto.getFeeWorkersCompensationDtoList() != null
				&& !feeTypeDto.getFeeWorkersCompensationDtoList().isEmpty()) {
			List<FeeWorkersCompensationDto> workersCompensationDtos = new ArrayList<FeeWorkersCompensationDto>();
			for (FeeWorkersCompensationDto workersCompensationDto : feeTypeDto.getFeeWorkersCompensationDtoList()) {
				FeeWorkersCompensation workersCompensation = new FeeWorkersCompensation();
				BeanUtils.copyProperties(workersCompensationDto, workersCompensation);
				workersCompensation.setUpdateCount(0);
				workersCompensation.setCreateDatetime(new Date());
				workersCompensation.setUpdateDatetime(new Date());
				workersCompensation = feeTypeDao.saveFeeWorkersCompensation(workersCompensation);
				BeanUtils.copyProperties(workersCompensation, workersCompensationDto);
				workersCompensationDtos.add(workersCompensationDto);
			}
			feeTypeDto.setFeeWorkersCompensationDtoList(workersCompensationDtos);
		}
		
		return feeTypeDto;

	}

	/**
	 * to get the all FeeType Combo list
	 * 
	 * @author svangara
	 */

	@Override
	public List<FeeTypeComboDto> getFeeTypeComboList(String feeType) {
		logger.info("LocationServiceImpl -> getFeeTypeComboList");
		List<FeeTypeComboDto> feeTypeComboList = new ArrayList<FeeTypeComboDto>();
		try {
			feeTypeComboList = feeTypeDao.getFeeTypeComboList(feeType);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return feeTypeComboList;
	}
	
	public void setFeeTypeDao(FeeTypeDao feeTypeDao) {
		this.feeTypeDao = feeTypeDao;
	}
	
}
