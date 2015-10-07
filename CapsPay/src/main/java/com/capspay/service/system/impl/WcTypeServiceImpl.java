package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.WcTypeDao;
import com.capspay.dto.combo.WcTypeComboDto;
import com.capspay.dto.system.WcTypeDto;
import com.capspay.model.system.WcType;
import com.capspay.service.system.WcTypeService;

/**
 * This service class performs CRUD operation for the ax_work_comp_def
 * 
 * @author svangara
 * 
 */
@Service(value = "wcTypeService")
@Transactional
public class WcTypeServiceImpl implements WcTypeService {
	private static final Logger logger = LoggerFactory.getLogger(WcTypeServiceImpl.class);

	@Autowired
	WcTypeDao wcTypeDao;

	/**
	 * get all wc type values from database and assign it to list of wctype
	 * dtos.
	 */
	@Override
	public List<WcTypeDto> getAllWcTypeList(String contractType) {
		List<WcType> wcTypesList = wcTypeDao.getAllWcTypeList(contractType);
		logger.info("WcTypeServiceImpl -> getAllWcTypeList");
		List<WcTypeDto> result = new ArrayList<WcTypeDto>();
		for (WcType wcType : wcTypesList) {
			WcTypeDto wcTypeDto = new WcTypeDto();
			BeanUtils.copyProperties(wcType, wcTypeDto);
			result.add(wcTypeDto);
		}
		return result;
	}

	/**
	 * adding/updating System wctype values to database.
	 */

	@Override
	public WcTypeDto saveOrUpdateWcType(WcTypeDto wcTypeDto) {
//		wcTypeDto.setUpdateUser(7003L);
		WcType wcType = new WcType();
		BeanUtils.copyProperties(wcTypeDto, wcType);
		if (wcType.getWorkersCompensationId() <= 0) {
			wcType.setWorkersCompensationId(null);
		}
		wcType = this.wcTypeDao.saveOrUpdateWcType(wcType);
		logger.info("WcTypeServiceImpl -> saveOrUpdateWcType");
		BeanUtils.copyProperties(wcType, wcTypeDto);
		return wcTypeDto;
	}
	
	/**
	 * to get the all Wc Type combo list by contract type
	 * 
	 * @author svangara
	 */

	@Override
	public List<WcTypeComboDto> getWcTypeComboListByContractType(String contractType) {
		logger.info("WcTypeServiceImpl -> getWcTypeComboListByContractType");
		List<WcTypeComboDto> wcTypeComboDtoList = new ArrayList<WcTypeComboDto>();
		try {
			wcTypeComboDtoList = wcTypeDao.getWcTypeComboListByContractType(contractType);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcTypeComboDtoList;
	}

	public void setWcTypeDao(WcTypeDao wcTypeDao) {
		this.wcTypeDao = wcTypeDao;
	}

}
