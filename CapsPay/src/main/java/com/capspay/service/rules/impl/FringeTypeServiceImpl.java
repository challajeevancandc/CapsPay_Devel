package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.FringeTypeDao;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.dto.rules.FringeTypeDto;
import com.capspay.model.rules.FringeType;
import com.capspay.service.rules.FringeTypeService;

/**
 * This service class performs CRUD operation for the fr_fringe_type(FringeType)
 * table
 * 
 * @author svangara
 * 
 */

@Service(value = "fringeTypeService")
@Transactional
public class FringeTypeServiceImpl implements FringeTypeService {
	private static final Logger logger = LoggerFactory.getLogger(FringeTypeServiceImpl.class);

	@Autowired
	FringeTypeDao fringeTypeDao;

	/**
	 * get all FringeType values from database and assign it to list of
	 * FringeType dtos.
	 */
	@Override
	public List<FringeTypeDto> getFringeTypeList() {
		List<FringeType> fringeTypeList = fringeTypeDao.getFringeTypeList();
		logger.info("FringeTypeServiceImpl -> getFringeTypeList");
		List<FringeTypeDto> result = new ArrayList<FringeTypeDto>();
		for (FringeType fringeType : fringeTypeList) {
			FringeTypeDto fringeTypeDto = new FringeTypeDto();
			BeanUtils.copyProperties(fringeType, fringeTypeDto);
			result.add(fringeTypeDto);
		}
		return result;
	}

	/**
	 * adding/updating setup FringeType values to database.
	 */

	@Override
	public FringeTypeDto saveOrUpdateFringeType(FringeTypeDto fringeTypeDto) {
		
		
		FringeType fringeType = new FringeType();
		BeanUtils.copyProperties(fringeTypeDto, fringeType);
		/*if (fringeType.getFringeTypeId() <= ) {
			fringeType.setFringeTypeId(null);
		}*/
		if (fringeType.getUpdateCount() == null) {
			fringeType.setUpdateCount(0);
		} else {
			fringeType.setUpdateCount(fringeType.getUpdateCount() + 1);
		}
		fringeType.setTk1Val("");
		fringeType.setTk2Val("");
		fringeType.setTk3Val("");
		fringeType.setTk4Val("");
		fringeType.setTk5Val("");
		fringeType = this.fringeTypeDao.saveOrUpdateFringeType(fringeType);
		
		logger.info("FringeTypeServiceImpl -> saveOrUpdateFringeType");
		BeanUtils.copyProperties(fringeType, fringeTypeDto);
		
		return fringeTypeDto;
		
	}

	/**
	 * To get the FringeType list for FringeType lines combo in Rules -
	 * FringeType
	 */

	@Override
	public List<FringeTypeComboDto> getFringeTypeComboList() {
		logger.info("FringeTypeServiceImpl -> getFringeTypeComboList");
		List<FringeType> fringeTypeArray = this.fringeTypeDao
				.getFringeTypeComboList();
		List<FringeTypeComboDto> fringeTypeComboDtoList = new ArrayList<FringeTypeComboDto>();
		for (FringeType fringeType : fringeTypeArray) {
			FringeTypeComboDto fringeTypeComboDto = new FringeTypeComboDto();
			fringeTypeComboDto.setFringeTypeId(fringeType.getFringeTypeId());
			fringeTypeComboDto.setFringeType(fringeType.getFringeType());
			fringeTypeComboDto.setFringeSubType(fringeType.getFringeSubType());
			fringeTypeComboDtoList.add(fringeTypeComboDto);
		}
		return fringeTypeComboDtoList;

	}

	public void setFringeTypeDao(FringeTypeDao fringeTypeDao) {
		this.fringeTypeDao = fringeTypeDao;
	}

}
