package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.HolidayDefinitionDao;
import com.capspay.dto.combo.HolidayDefinitionComboDto;
import com.capspay.dto.system.HolidayDefinitionDto;
import com.capspay.model.system.HolidayDefinition;
import com.capspay.service.system.HolidayDefinitionService;

/**
 * This service class performs CRUD operation for the su_holiday_def table
 * 
 * @author svangara
 * 
 */
@Service(value = "holidayDefinitionService")
@Transactional
public class HolidayDefinitionServiceImpl implements HolidayDefinitionService {
	private static final Logger logger = LoggerFactory
			.getLogger(HolidayDefinitionServiceImpl.class);

	@Autowired
	HolidayDefinitionDao holidayDefinitionDao;

	/**
	 * get all Holiday definition values from database and assign it to list of
	 * holiday definition dtos.
	 */
	@Override
	public List<HolidayDefinitionDto> getAllHolidayDetails() {
		List<HolidayDefinition> holidayDefinitionList = holidayDefinitionDao
				.getAllHolidayDetails();
		logger.info("HolidayDefinitionServiceImpl -> getAllHolidayDetails");
		List<HolidayDefinitionDto> result = new ArrayList<HolidayDefinitionDto>();
		for (HolidayDefinition holidayDefinition : holidayDefinitionList) {
			HolidayDefinitionDto holidayDefinitionDto = new HolidayDefinitionDto();
			BeanUtils.copyProperties(holidayDefinition, holidayDefinitionDto);
			result.add(holidayDefinitionDto);
		}
		return result;
	}

	/**
	 * adding Holiday Definition values to database.
	 */
	@Override
	public HolidayDefinitionDto saveOrUpdateHolidayDefinition(HolidayDefinitionDto holidayDefinitionDto) {
		//holidayDefinitionDto.setUpdateUser(8264L);
		HolidayDefinition holidayDefinition = new HolidayDefinition();
		BeanUtils.copyProperties(holidayDefinitionDto, holidayDefinition);
		if (holidayDefinition.getHolidayDefinitionId() <= 0) {
			holidayDefinition.setHolidayDefinitionId(null);
		}
		holidayDefinition = this.holidayDefinitionDao.saveOrUpdateHolidayDefinition(holidayDefinition);
		logger.info("LocationServiceImpl -> saveOrUpdateLocation");
		BeanUtils.copyProperties(holidayDefinition, holidayDefinitionDto);
		return holidayDefinitionDto;
	}
	/*@Override
	public HolidayDefinitionDto addHolidayDefinition(
			HolidayDefinitionDto holidayDefinitionDto) {
		holidayDefinitionDto.setUpdateUser(8264L);
		HolidayDefinition holidayDefinition = new HolidayDefinition();
		BeanUtils.copyProperties(holidayDefinitionDto, holidayDefinition);
		holidayDefinition = this.holidayDefinitionDao
				.addHolidayDefinition(holidayDefinition);
		logger.info("HolidayDefinitionServiceImpl -> addHolidayDefinition");
		BeanUtils.copyProperties(holidayDefinition, holidayDefinitionDto);
		return holidayDefinitionDto;
	}*/

	/**
	 * to get the all HolidayDefinition combo list
	 * 
	 * @author svangara
	 */

	@Override
	public List<HolidayDefinitionComboDto> getHolidayDefinitionComboList(
			String filterParam) {
		List<HolidayDefinition> holidayDefinitionList = holidayDefinitionDao.getHolidayDefinitionComboList(filterParam);
		logger.info("HolidayDefinitionServiceImpl -> getHolidayDefinitionComboList");
		List<HolidayDefinitionComboDto> holidayDefinitionComboDtoList = new ArrayList<HolidayDefinitionComboDto>();
		for (HolidayDefinition holidayDefinition : holidayDefinitionList) {
			HolidayDefinitionComboDto holidayDefinitionComboDto = new HolidayDefinitionComboDto();
			holidayDefinitionComboDto.setHolidayDefinitionId(holidayDefinition.getHolidayDefinitionId());
			holidayDefinitionComboDto
					.setHolidayCode(holidayDefinition.getHolidayCode());
			holidayDefinitionComboDto
					.setHolidayName(holidayDefinition.getHolidayName());
			holidayDefinitionComboDto
					.setHolidayOrder(holidayDefinition.getHolidayOrder());
			holidayDefinitionComboDtoList.add(holidayDefinitionComboDto);
		}
		return holidayDefinitionComboDtoList;
	}

	public void setHolidayDefinitionDao(
			HolidayDefinitionDao holidayDefinitionDao) {
		this.holidayDefinitionDao = holidayDefinitionDao;
	}

}
