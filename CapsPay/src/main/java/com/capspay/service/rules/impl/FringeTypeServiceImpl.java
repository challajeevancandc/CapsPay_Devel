package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.FringeTypeDao;
import com.capspay.dto.combo.FringeTypeComboDto;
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
	private static final Logger logger = LoggerFactory
			.getLogger(FringeTypeServiceImpl.class);

	@Autowired
	FringeTypeDao fringeTypeDao;

	/**
	 * To get the FringeType list for FringeType lines combo in Rules -
	 * FringeType
	 */

	@Override
	public List<FringeTypeComboDto> getFringeTypeComboList() {
		logger.info("FringeTypeServiceImpl -> getFringeTypeComboList");
		List<Object[]> fringeTypeArray = this.fringeTypeDao
				.getFringeTypeComboList();
		List<FringeTypeComboDto> fringeTypeComboDtoList = new ArrayList<FringeTypeComboDto>();
		for (Object[] fringeType : fringeTypeArray) {
			FringeTypeComboDto fringeTypeComboDto = new FringeTypeComboDto();
			fringeTypeComboDto.setId((Long) fringeType[0]);
			fringeTypeComboDto.setFringeType((String) fringeType[1]);
			fringeTypeComboDto.setFringeSubType((String) fringeType[2]);
			fringeTypeComboDtoList.add(fringeTypeComboDto);
		}
		return fringeTypeComboDtoList;

	}

	public void setFringeTypeDao(FringeTypeDao fringeTypeDao) {
		this.fringeTypeDao = fringeTypeDao;
	}

}
