package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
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

	@Override
	public List<OverheadTypeDto> getOverheadTypeList(Integer eorId) throws Exception {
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public OverheadTypeDto saveOrUpdateOverheadType(OverheadTypeDto overheadTypeDto) throws Exception {
		logger.info("OverheadTypeServiceImpl -> saveOrUpdateOverheadType");
		try {
			OverheadType overheadType = new OverheadType();
			
			//Concurrency Control
			if (overheadTypeDto.getOverheadTypeId() != null && overheadTypeDto.getOverheadTypeId() > 0) {
				overheadType = getEntityById(OverheadType.class, overheadTypeDto.getOverheadTypeId());
				checkConcurrencyControl(overheadType.getUpdateCount(), overheadTypeDto.getUpdateCount());
			}

			//Save/Update/Delete OverheadType
			BeanUtils.copyProperties(overheadTypeDto, overheadType);
			if (overheadType.getOverheadTypeId() == null || overheadType.getOverheadTypeId() <= 0) {
				overheadType.setOverheadTypeId(null);
				overheadType.setUpdateCount(0);
			} else {
				overheadType.setUpdateCount(overheadTypeDto.getUpdateCount() + 1);
			}
			if (overheadType.getEorId() == null || overheadType.getEorId() == 0) {
				overheadType.setEorId(null);
			}
			overheadType.setUpdateDatetime(new Date());
			overheadType = this.overheadTypeDao.saveOrUpdateOverheadType(overheadType);
			BeanUtils.copyProperties(overheadType, overheadTypeDto);
			return overheadTypeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<OverheadTypeComboDto> getOverheadTypeComboList(Integer eorId) throws Exception {
		logger.info("OverheadTypeServiceImpl -> getOverheadTypeComboList");
		try {
			List<OverheadTypeComboDto> overheadTypeComboDtoList = overheadTypeDao.getOverheadTypeComboList(eorId);
			return overheadTypeComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setOverheadTypeDao(OverheadTypeDao overheadTypeDao) {
		this.overheadTypeDao = overheadTypeDao;
	}

}
