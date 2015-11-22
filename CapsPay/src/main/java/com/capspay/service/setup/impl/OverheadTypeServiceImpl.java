package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;
import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.capspay.dao.setup.OverheadTypeDao;
import com.capspay.dto.combo.OverheadTypeComboDto;
import com.capspay.dto.setup.OverheadTypeDto;
import com.capspay.model.setup.OverheadType;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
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
public class OverheadTypeServiceImpl extends ConcurrencyControllServiceUtility implements OverheadTypeService {
	
	private static final Logger logger = LoggerFactory.getLogger(OverheadTypeService.class);

	@Autowired
	OverheadTypeDao overheadTypeDao;

	/**
	 * get all OverheadType values from database and assign it to list of
	 * OverheadType dtos.
	 */
	@Override
	public List<OverheadTypeDto> getOverheadTypeList(Long eorId) throws Exception {
		logger.info("OverheadTypeServiceImpl -> getOverheadTypeList");
		try {
			List<OverheadType> overheadTypeList = overheadTypeDao.getOverheadTypeList(eorId);
			List<OverheadTypeDto> result = new ArrayList<OverheadTypeDto>();
			for (OverheadType overheadType : overheadTypeList) {
				OverheadTypeDto overheadTypeDto = new OverheadTypeDto();
				BeanUtils.copyProperties(overheadType, overheadTypeDto);
				result.add(overheadTypeDto);
			}
			return result;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * adding/updating setup OverheadType values to database.
	 */

	@Override
	public OverheadTypeDto saveOrUpdateOverheadType(OverheadTypeDto overheadTypeDto) throws Exception {
		logger.info("OverheadTypeServiceImpl -> saveOrUpdateOverheadType");
		try {
			OverheadType overheadType = new OverheadType();
			if (overheadTypeDto.getOverheadTypeId() != null && overheadTypeDto.getOverheadTypeId() > 0) {
				overheadType = getEntityById(OverheadType.class,overheadTypeDto.getOverheadTypeId());
				checkConcurrencyControl(overheadType.getUpdateCount(),overheadTypeDto.getUpdateCount());
			}

			BeanUtils.copyProperties(overheadTypeDto, overheadType);
			if(overheadType.getOverheadTypeId()<=0){
				overheadType.setOverheadTypeId(null);
			}
			overheadType = this.overheadTypeDao.saveOrUpdateOverheadType(overheadType);
			BeanUtils.copyProperties(overheadType, overheadTypeDto);
			return overheadTypeDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;		
			}
	}
	
	/**
	 * to get the all OverheadType combo list based on eorid
	 * 
	 * @author svangara
	 */

	@Override
	public List<OverheadTypeComboDto> getOverheadTypeComboList(Long eorId) throws Exception {
		logger.info("OverheadTypeServiceImpl -> getOverheadTypeComboList");
		try {
			List<OverheadTypeComboDto> overheadTypeComboDtoList = overheadTypeDao.getOverheadTypeComboList(eorId);
			return overheadTypeComboDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setOverheadTypeDao(OverheadTypeDao overheadTypeDao) {
		this.overheadTypeDao = overheadTypeDao;
	}

}
