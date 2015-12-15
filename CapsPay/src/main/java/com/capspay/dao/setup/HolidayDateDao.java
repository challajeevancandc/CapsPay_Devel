package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.model.setup.HolidayDate;

public interface HolidayDateDao {

	List<HolidayDateDto> getHolidayDateList(Integer year);

	HolidayDate saveOrUpdateHolidayDate(HolidayDate holidayDate);

	void insertPreviousYearHolidayDates(Integer updateUser, Integer year);

}
