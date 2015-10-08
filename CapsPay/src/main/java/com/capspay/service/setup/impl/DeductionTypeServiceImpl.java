package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.DeductionTypeDao;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.setup.DeductionType;
import com.capspay.service.setup.DeductionTypeService;

@Service(value = "deductionTypeService")
@Transactional
public class DeductionTypeServiceImpl implements DeductionTypeService {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionTypeServiceImpl.class);
	
	@Autowired
	DeductionTypeDao deductionTypeDao;
	
	/**
	 * get all DeductionType values from database and assign it to list of
	 * DeductionType dtos.
	 */

	@Override
	public List<DeductionTypeDto> getDeductionTypeList(Long deductionClassId) {
		List<DeductionTypeDto> deductionTypeList = this.deductionTypeDao.getDeductionTypeList(deductionClassId);
		logger.info("DeductionTypeServiceImpl -> getDeductionTypeList");
		return deductionTypeList;
	}
	
	/**
	 * adding/updating/deleting  DeductionType values to database.
	 */

	@Override
	public DeductionTypeDto saveOrUpateDeductionType(DeductionTypeDto deductionTypeDto) {
		logger.info("DeductionTypeServiceImpl -> saveOrUpateDeductionType");		

		DeductionType deductionType = new DeductionType();
		BeanUtils.copyProperties(deductionTypeDto, deductionType);
		
		if (deductionType.getDeductionTypeId() == null || deductionType.getDeductionTypeId() <= 0) {
			deductionType.setDeductionTypeId(null);
			deductionType.setUpdateCount(0);
			deductionType.setCreateDatetime(new Date());
		} else {
			deductionType.setUpdateCount(deductionTypeDto.getUpdateCount() + 1);
		}
		deductionType.setUpdateDatetime(new Date());
		deductionType = this.deductionTypeDao.saveOrUpateDeductionType(deductionType);
		BeanUtils.copyProperties(deductionType, deductionTypeDto);
		if(deductionTypeDto.getDeleted() != 1) {
			DeductionClass deductionClass = this.deductionTypeDao.getDeductionClassById(deductionType.getDeductionClassId());
			deductionTypeDto.setDeductionClassId(deductionClass.getDeductionClassId());
			deductionTypeDto.setDeductionClass(deductionClass.getDescription());
		}
		return deductionTypeDto;
	}
	
	/**
	 * get all DeductionType Combo
	 */
	@Override
	public List<DeductionTypeComboDto> getDeductionTypeComboList() {
		List<DeductionTypeComboDto> deductionTypeComboList = this.deductionTypeDao.getDeductionTypeComboList();
		logger.info("DeductionTypeServiceImpl -> getDeductionTypeComboList");
		return deductionTypeComboList;
	}

	public void setDeductionTypeDao(DeductionTypeDao deductionTypeDao) {
		this.deductionTypeDao = deductionTypeDao;
	}

}
