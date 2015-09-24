package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.HolidayDateDao;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.model.setup.HolidayDate;
import com.capspay.model.system.HolidayDefinition;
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
	public List<HolidayDateDto> getHolidayDateList(final Integer year) {
		
		List<HolidayDate> holidayDateList = holidayDateDao.getHolidayDateList(year);
		logger.info("HolidayDateServiceImpl -> getHolidayDateList");
		List<HolidayDateDto> resultList = new ArrayList<HolidayDateDto>();
		
		for(HolidayDate holidayDate : holidayDateList){
			HolidayDateDto holidayDateDto = new HolidayDateDto();
			BeanUtils.copyProperties(holidayDate, holidayDateDto);
			
			HolidayDefinition holidayDefinition = holidayDate.getHolidayDefinitions();
			holidayDateDto.setHolidayOrder(holidayDefinition.getHolidayOrder());
			holidayDateDto.setHolidayName(holidayDefinition.getHolidayName());
			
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
			holidayDate.setUpdateCount(0);
		}else{
			holidayDate.setUpdateCount(holidayDateDto.getUpdateCount()+1);
		}
		holidayDate.setUpdateDatetime(new Date());
		holidayDate = this.holidayDateDao.saveOrUpdateHolidayDate(holidayDate);
		BeanUtils.copyProperties(holidayDate, holidayDateDto);
		/*if(holidayDateDto.getDeleted()!=1){
			HolidayDefinition holidayDefinition = this.holidayDateDao.getHolidayDateList(holidayDate.get)
		}*/
		return holidayDateDto;
	}

}
