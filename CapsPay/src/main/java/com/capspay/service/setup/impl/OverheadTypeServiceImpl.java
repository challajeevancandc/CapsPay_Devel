package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.OverheadTypeDao;
import com.capspay.dto.combo.OverheadTypeComboDto;
import com.capspay.dto.setup.OverheadTypeDto;
import com.capspay.model.setup.OverheadType;
import com.capspay.service.setup.OverheadTypeService;

/**
 * This service class performs CRUD operation for the cc_overhead_type(setup
 * OverheadType) table
 * 
 * @author svangara
 * 
 */
@Service(value = "overheadTypeService")
@Transactional
public class OverheadTypeServiceImpl implements OverheadTypeService {
	
	private static final Logger logger = LoggerFactory.getLogger(OverheadTypeService.class);

	@Autowired
	OverheadTypeDao overheadTypeDao;

	/**
	 * get all OverheadType values from database and assign it to list of
	 * OverheadType dtos.
	 */
	@Override
	public List<OverheadTypeDto> getOverheadTypeList(Long eorId) {
		List<OverheadType> overheadTypeList = overheadTypeDao.getOverheadTypeList(eorId);
		logger.info("OverheadTypeServiceImpl -> getOverheadTypeList");
		List<OverheadTypeDto> result = new ArrayList<OverheadTypeDto>();
		for (OverheadType overheadType : overheadTypeList) {
			OverheadTypeDto overheadTypeDto = new OverheadTypeDto();
			BeanUtils.copyProperties(overheadType, overheadTypeDto);
			result.add(overheadTypeDto);
		}
		return result;
	}

	/**
	 * adding/updating setup OverheadType values to database.
	 */

	@Override
	public OverheadTypeDto saveOrUpdateOverheadType(OverheadTypeDto overheadTypeDto) {
		//overheadTypeDto.setUpdateUser(8264L);
		OverheadType overheadType = new OverheadType();
		BeanUtils.copyProperties(overheadTypeDto, overheadType);
		if(overheadType.getOverheadTypeId()<=0){
			overheadType.setOverheadTypeId(null);
		}
		overheadType = this.overheadTypeDao.saveOrUpdateOverheadType(overheadType);
		logger.info("OverheadTypeServiceImpl -> saveOrUpdateOverheadType");
		BeanUtils.copyProperties(overheadType, overheadTypeDto);
		return overheadTypeDto;
	}
	
	/**
	 * to get the all OverheadType combo list based on eorid
	 * 
	 * @author svangara
	 */

	@Override
	public List<OverheadTypeComboDto> getOverheadTypeComboList(Long eorId,String filterParam) {
		List<OverheadType> overheadTypeList = overheadTypeDao.getOverheadTypeComboList(eorId,filterParam);
		logger.info("OverheadTypeServiceImpl -> getOverheadTypeComboList");
		List<OverheadTypeComboDto> overheadTypeComboDtoList = new ArrayList<OverheadTypeComboDto>();
		for (OverheadType overheadType : overheadTypeList) {
			OverheadTypeComboDto overheadTypeComboDto = new OverheadTypeComboDto();
			overheadTypeComboDto.setOverheadTypeId(overheadType.getOverheadTypeId());
			overheadTypeComboDto.setOverheadType(overheadType.getOverheadType());
			overheadTypeComboDto.setDescription(overheadType.getDescription());
			overheadTypeComboDtoList.add(overheadTypeComboDto);
		}
		return overheadTypeComboDtoList;
	}

	public void setOverheadTypeDao(OverheadTypeDao overheadTypeDao) {
		this.overheadTypeDao = overheadTypeDao;
	}

}
