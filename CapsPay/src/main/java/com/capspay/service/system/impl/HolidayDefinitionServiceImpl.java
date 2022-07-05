package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.HolidayDefinitionDao;
import com.capspay.dto.combo.HolidayDefinitionComboDto;
import com.capspay.dto.system.HolidayDefinitionDto;
import com.capspay.model.system.HolidayDefinition;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.HolidayDefinitionService;

/**
 * This service class performs CRUD operation for the su_holiday_def table
 * 
 * @author svangara
 * 
 */
@Service(value = "holidayDefinitionService")
@Transactional
public class HolidayDefinitionServiceImpl extends ConcurrencyControllServiceUtility implements HolidayDefinitionService {

	private static final Logger logger = LoggerFactory.getLogger(HolidayDefinitionServiceImpl.class);

	@Autowired
	HolidayDefinitionDao holidayDefinitionDao;

	@Override
	@Transactional(readOnly = true)
	public List<HolidayDefinitionDto> getAllHolidayDetails() throws Exception {
		logger.info("HolidayDefinitionServiceImpl -> getAllHolidayDetails");
		try {
			List<HolidayDefinitionDto> holidayDefinitionList = holidayDefinitionDao.getAllHolidayDetails();
			return holidayDefinitionList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public HolidayDefinitionDto saveOrUpdateHolidayDefinition(HolidayDefinitionDto holidayDefinitionDto) throws Exception {
		logger.info("HolidayDefinitionServiceImpl -> saveOrUpdateHolidayDefinition");
		try {
			HolidayDefinition holidayDefinition = new HolidayDefinition();
			if (holidayDefinitionDto.getHolidayDefinitionId() != null && holidayDefinitionDto.getHolidayDefinitionId() > 0) {
				holidayDefinition = (HolidayDefinition) getEntityById(HolidayDefinition.class, holidayDefinitionDto.getHolidayDefinitionId());
				checkConcurrencyControl(holidayDefinition.getUpdateCount(), holidayDefinitionDto.getUpdateCount());
			}
			BeanUtils.copyProperties(holidayDefinitionDto, holidayDefinition);
			if (holidayDefinition.getHolidayDefinitionId() == null || holidayDefinition.getHolidayDefinitionId() <= 0) {
				holidayDefinition.setHolidayDefinitionId(null);
				holidayDefinition.setUpdateCount(0);
			} else {
				holidayDefinition.setUpdateCount(holidayDefinitionDto.getUpdateCount() + 1);
			}
			holidayDefinition.setUpdateDatetime(new Date());
			holidayDefinition = this.holidayDefinitionDao.saveOrUpdateHolidayDefinition(holidayDefinition);
			BeanUtils.copyProperties(holidayDefinition, holidayDefinitionDto);
			return holidayDefinitionDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<HolidayDefinitionComboDto> getHolidayDefinitionComboList(String filterParam) throws Exception {
		List<HolidayDefinition> holidayDefinitionList = holidayDefinitionDao.getHolidayDefinitionComboList(filterParam);
		logger.info("HolidayDefinitionServiceImpl -> getHolidayDefinitionComboList");
		List<HolidayDefinitionComboDto> holidayDefinitionComboDtoList = new ArrayList<HolidayDefinitionComboDto>();
		for (HolidayDefinition holidayDefinition : holidayDefinitionList) {
			HolidayDefinitionComboDto holidayDefinitionComboDto = new HolidayDefinitionComboDto();
			holidayDefinitionComboDto.setHolidayDefinitionId(holidayDefinition.getHolidayDefinitionId());
			holidayDefinitionComboDto.setHolidayCode(holidayDefinition.getHolidayCode());
			holidayDefinitionComboDto.setHolidayName(holidayDefinition.getHolidayName());
			holidayDefinitionComboDto.setHolidayOrder(holidayDefinition.getHolidayOrder());
			holidayDefinitionComboDtoList.add(holidayDefinitionComboDto);
		}
		return holidayDefinitionComboDtoList;
	}

	public void setHolidayDefinitionDao(HolidayDefinitionDao holidayDefinitionDao) {
		this.holidayDefinitionDao = holidayDefinitionDao;
	}

}
