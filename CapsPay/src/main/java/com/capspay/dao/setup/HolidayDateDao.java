package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.HolidayDate;

public interface HolidayDateDao {
	
	List<HolidayDate> getHolidayDateList(Integer year);

	HolidayDate saveOrUpdateHolidayDate(HolidayDate holidayDate);
	
	void insertPreviousYearHolidayDates(Long updateUser, Integer year);

}
