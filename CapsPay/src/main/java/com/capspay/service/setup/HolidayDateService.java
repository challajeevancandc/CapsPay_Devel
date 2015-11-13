package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.HolidayDateDto;

public interface HolidayDateService {
	
	HolidayDateDto saveOrUpdateHolidayDate(HolidayDateDto holidayDateDto) throws Exception;

	List<HolidayDateDto> getHolidayDateList(Integer year, boolean isCopyPreviousYear) throws Exception;

}
