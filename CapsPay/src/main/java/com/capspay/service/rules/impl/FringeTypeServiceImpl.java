package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.rules.FringeTypeDao;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.dto.rules.FringeTypeDto;
import com.capspay.model.rules.FringeType;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.FringeTypeService;
import com.capspay.utils.ApplicationConstants;

/**
 * This service class performs CRUD operation for the fr_fringe_type(FringeType)
 * table
 * 
 * @author svangara
 * 
 */

@Service(value = "fringeTypeService")
@Transactional
public class FringeTypeServiceImpl extends ConcurrencyControllServiceUtility implements FringeTypeService {
	
	private static final Logger logger = LoggerFactory.getLogger(FringeTypeServiceImpl.class);

	@Autowired
	FringeTypeDao fringeTypeDao;

	/**
	 * get all FringeType values from database and assign it to list of
	 * FringeType dtos.
	 * @throws Exception 
	 */
	@Override
	public List<FringeTypeDto> getFringeTypeList() throws Exception {
		logger.info("FringeTypeServiceImpl -> getFringeTypeList");
		try {
			return fringeTypeDao.getFringeTypeList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * adding/updating setup FringeType values to database.
	 */

	@Override
	public FringeTypeDto saveOrUpdateFringeType(FringeTypeDto fringeTypeDto) throws Exception {
		logger.info("FringeTypeServiceImpl -> saveOrUpdateFringeType");
		try {
			FringeType fringeType = new FringeType();
			if (fringeTypeDto.getFringeTypeId() != null && fringeTypeDto.getFringeTypeId() > 0) {
				fringeType = getEntityById(FringeType.class, fringeTypeDto.getFringeTypeId());
				checkConcurrencyControl(fringeType.getUpdateCount(), fringeTypeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(fringeTypeDto, fringeType);
			if (fringeType.getFringeTypeId() == null || fringeType.getFringeTypeId() < 1) {
				fringeType.setFringeTypeId(null);
				fringeType.setUpdateCount(0);
			} else {
				fringeType.setUpdateCount(fringeTypeDto.getUpdateCount() + 1);
			}
			fringeType.setUpdateDatetime(new Date());
			fringeType.setTk1Val(ApplicationConstants.EMPTY_STRING);
			fringeType.setTk2Val(ApplicationConstants.EMPTY_STRING);
			fringeType.setTk3Val(ApplicationConstants.EMPTY_STRING);
			fringeType.setTk4Val(ApplicationConstants.EMPTY_STRING);
			fringeType.setTk5Val(ApplicationConstants.EMPTY_STRING);
			fringeType = this.fringeTypeDao.saveOrUpdateFringeType(fringeType);
			BeanUtils.copyProperties(fringeType, fringeTypeDto);
			return fringeTypeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		
	}

	/**
	 * To get the FringeType list for FringeType lines combo in Rules -
	 * FringeType
	 */

	@Override
	public List<FringeTypeComboDto> getFringeTypeComboList() throws Exception {
		logger.info("FringeTypeServiceImpl -> getFringeTypeComboList");
		try {
			List<FringeType> fringeTypeArray = this.fringeTypeDao.getFringeTypeComboList();
			List<FringeTypeComboDto> fringeTypeComboDtoList = new ArrayList<FringeTypeComboDto>();
			for (FringeType fringeType : fringeTypeArray) {
				FringeTypeComboDto fringeTypeComboDto = new FringeTypeComboDto();
				fringeTypeComboDto.setFringeTypeId(fringeType.getFringeTypeId());
				fringeTypeComboDto.setFringeType(fringeType.getFringeType());
				fringeTypeComboDto.setFringeSubType(fringeType.getFringeSubType());
				fringeTypeComboDto.setIs401k(fringeType.getIs401k());
				
				fringeTypeComboDtoList.add(fringeTypeComboDto);
			}
			return fringeTypeComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setFringeTypeDao(FringeTypeDao fringeTypeDao) {
		this.fringeTypeDao = fringeTypeDao;
	}

}
