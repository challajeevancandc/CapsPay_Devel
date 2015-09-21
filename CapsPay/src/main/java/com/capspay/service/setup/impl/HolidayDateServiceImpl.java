package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.HolidayDateDao;
import com.capspay.dto.setup.HolidayDateDefinitionDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.model.setup.HolidayDate;
import com.capspay.model.setup.HolidayDateDefinition;
import com.capspay.service.setup.HolidayDateService;

/**
 * This service class performs CRUD operation for the su_holiday_date(HolidayDate) table
 * 
 * @author apuppala
 * 
 */

@Service(value = "holidayDateService")
@Transactional
public class HolidayDateServiceImpl implements HolidayDateService {
	
	private static final Logger logger = LoggerFactory.getLogger(HolidayDateServiceImpl.class);
	
	@Autowired
	HolidayDateDao holidayDateDao;

	@Override
	public List<HolidayDateDto> getHolidayDateList() {
		
		List<HolidayDate> holidayDateList = holidayDateDao.getHolidayDateList();
		logger.info("HolidayDateServiceImpl -> getHolidayDateList");
		List<HolidayDateDto> resultList = new ArrayList<HolidayDateDto>();
		for(HolidayDate holidayDate : holidayDateList){
			HolidayDateDto holidayDateDto = new HolidayDateDto();
			BeanUtils.copyProperties(holidayDate, holidayDateDto);
			
			List<HolidayDateDefinition> holidayDefinitionList = holidayDate.getHolidayDefinitions();
			List<HolidayDateDefinitionDto> holidayDateDefinitionDtoList = new ArrayList<HolidayDateDefinitionDto>();
			
			if (holidayDefinitionList != null && !holidayDefinitionList.isEmpty()) {
				for (HolidayDateDefinition holidayDateDefinition : holidayDefinitionList) {
					HolidayDateDefinitionDto holidayDateDefinitionDto = new HolidayDateDefinitionDto(); 
					BeanUtils.copyProperties(holidayDateDefinition, holidayDateDefinitionDto);
					holidayDateDefinitionDtoList.add(holidayDateDefinitionDto);
				}
			}
			
			holidayDateDto.setHolidayDefinitionList(holidayDateDefinitionDtoList);
			
			resultList.add(holidayDateDto);
		}
		return resultList;
	}

	@Override
	public HolidayDateDto saveOrUpdateHolidayDate(HolidayDateDto holidayDateDto) {
		logger.info("HolidayDateServiceImpl -> saveOrUpdateHolidayDate");
		HolidayDate holidayDate = new HolidayDate();
		BeanUtils.copyProperties(holidayDateDto, holidayDate);
		if(holidayDate.getHolidayDateId() <= 0){
			holidayDate.setHolidayDateId(null);
		}
		holidayDate = this.holidayDateDao.saveOrUpdateHolidayDate(holidayDate);
		BeanUtils.copyProperties(holidayDate, holidayDateDto);
		return holidayDateDto;
	}

}
