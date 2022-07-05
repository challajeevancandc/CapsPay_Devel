package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.HolidayDateDao;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.model.setup.HolidayDate;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.HolidayDateService;

/**
 * 
 * @author apuppala
 * 
 */

@Service(value = "holidayDateService")
@Transactional
public class HolidayDateServiceImpl extends ConcurrencyControllServiceUtility implements HolidayDateService {

	private static final Logger logger = LoggerFactory.getLogger(HolidayDateServiceImpl.class);

	@Autowired
	HolidayDateDao holidayDateDao;

	@Override
	public List<HolidayDateDto> getHolidayDateList(final Integer year, boolean isCopyPreviousYear) throws Exception {
		logger.info("HolidayDateServiceImpl -> getHolidayDateList");
		try {
			if (isCopyPreviousYear) {
				//Copying Previous year Holidays
				holidayDateDao.insertPreviousYearHolidayDates(0, year);
			}
			//Reading Holiday dates
			return holidayDateDao.getHolidayDateList(year);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public HolidayDateDto saveOrUpdateHolidayDate(HolidayDateDto holidayDateDto) throws Exception {
		logger.info("HolidayDateServiceImpl -> saveOrUpdateHolidayDate");
		try {
			HolidayDate holidayDate = new HolidayDate();
			//Concurrency Control
			if (holidayDateDto.getHolidayDateId() != null && holidayDateDto.getHolidayDateId() > 0) {
				holidayDate = getEntityById(HolidayDate.class, holidayDateDto.getHolidayDateId());
				checkConcurrencyControl(holidayDate.getUpdateCount(), holidayDateDto.getUpdateCount());
			}
			BeanUtils.copyProperties(holidayDateDto, holidayDate);
			//Save/Update/Delete Holiday dates
			if (holidayDate.getHolidayDateId() == null || holidayDate.getHolidayDateId() <= 0) {
				holidayDate.setHolidayDateId(null);
				holidayDate.setUpdateCount(0);
			} else {
				holidayDate.setUpdateCount(holidayDateDto.getUpdateCount() + 1);
			}
			holidayDate.setUpdateDatetime(new Date());
			holidayDate = this.holidayDateDao.saveOrUpdateHolidayDate(holidayDate);
			
			BeanUtils.copyProperties(holidayDate, holidayDateDto);
			return holidayDateDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

}
