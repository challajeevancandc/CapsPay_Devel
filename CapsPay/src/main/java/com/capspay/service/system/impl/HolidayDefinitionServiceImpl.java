package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.controller.system.HireLocationController;
import com.capspay.dao.system.HolidayDefinitionDao;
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
	public void addHolidayDefinition(HolidayDefinitionDto holidayDefinitionDto) {
		logger.info("HolidayDefinitionServiceImpl -> addHolidayDefinition");
		int updateCount = 0;
		updateCount = (holidayDefinitionDto.getId() != null) ? (holidayDefinitionDto
				.getUpdateCount() + 1) : 0;
		holidayDefinitionDto.setUpdateCount(updateCount);
		holidayDefinitionDto.setUpdateUser(8264L);
		Date today = new Date();
		holidayDefinitionDto.setUpdateDateTime(today);
		HolidayDefinition holidayDefinition = new HolidayDefinition();
		BeanUtils.copyProperties(holidayDefinitionDto, holidayDefinition);
		this.holidayDefinitionDao.addHolidayDefinition(holidayDefinition);

	}

	public void setHolidayDefinitionDao(
			HolidayDefinitionDao holidayDefinitionDao) {
		this.holidayDefinitionDao = holidayDefinitionDao;
	}

}
