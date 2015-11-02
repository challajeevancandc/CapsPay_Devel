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
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.DeductionTypeService;

@Service(value = "deductionTypeService")
@Transactional
public class DeductionTypeServiceImpl extends ConcurrencyControllServiceUtility implements DeductionTypeService {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionTypeServiceImpl.class);
	
	@Autowired
	DeductionTypeDao deductionTypeDao;
	
	/**
	 * get all DeductionType values from database and assign it to list of
	 * DeductionType dtos.
	 */

	@Override
	public List<DeductionTypeDto> getDeductionTypeList(Long deductionClassId) throws Exception {
		logger.info("DeductionTypeServiceImpl -> getDeductionTypeList");
		try {
			List<DeductionTypeDto> deductionTypeList = this.deductionTypeDao.getDeductionTypeList(deductionClassId);
			return deductionTypeList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * adding/updating/deleting  DeductionType values to database.
	 */

	@Override
	public DeductionTypeDto saveOrUpateDeductionType(DeductionTypeDto deductionTypeDto) throws Exception {
		logger.info("DeductionTypeServiceImpl -> saveOrUpateDeductionType");		

		try {
			DeductionType deductionType = new DeductionType();
			if (deductionTypeDto.getDeductionTypeId() != null && deductionTypeDto.getDeductionTypeId() > 0) {
				deductionType = getEntityById(DeductionType.class,deductionTypeDto.getDeductionTypeId());
				checkConcurrencyControl(deductionType.getUpdateCount(),deductionTypeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(deductionTypeDto, deductionType);
			
			if (deductionType.getDeductionTypeId() == null || deductionType.getDeductionTypeId() <= 0) {
				deductionType.setDeductionTypeId(null);
				deductionType.setUpdateCount(0);
				deductionType.setCreateDatetime(new Date());
			} else {
				deductionType.setUpdateCount(deductionTypeDto.getUpdateCount() + 1);
			}
			deductionType.setUpdateDatetime(new Date());
			if (deductionType.getIsAllowForBatch() == null) {
				deductionType.setIsAllowForBatch(0);
			}
			if (deductionType.getIsAllowForTc() == null) {
				deductionType.setIsAllowForTc(0);
			}
			deductionType = this.deductionTypeDao.saveOrUpateDeductionType(deductionType);
			BeanUtils.copyProperties(deductionType, deductionTypeDto);
			if(deductionTypeDto.getDeleted() != 1) {
				DeductionClass deductionClass = this.deductionTypeDao.getDeductionClassById(deductionType.getDeductionClassId());
				deductionTypeDto.setDeductionClassId(deductionClass.getDeductionClassId());
				deductionTypeDto.setDeductionClass(deductionClass.getDescription());
			}
			return deductionTypeDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * get all DeductionType Combo
	 */
	@Override
	public List<DeductionTypeComboDto> getDeductionTypeComboList() throws Exception {
		logger.info("DeductionTypeServiceImpl -> getDeductionTypeComboList");
		try {
			List<DeductionTypeComboDto> deductionTypeComboList = this.deductionTypeDao.getDeductionTypeComboList();
			return deductionTypeComboList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setDeductionTypeDao(DeductionTypeDao deductionTypeDao) {
		this.deductionTypeDao = deductionTypeDao;
	}

}
