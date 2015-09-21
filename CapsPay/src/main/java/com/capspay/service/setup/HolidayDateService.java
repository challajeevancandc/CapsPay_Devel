package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.HolidayDateDto;

public interface HolidayDateService {
	
	List<HolidayDateDto> getHolidayDateList();

	HolidayDateDto saveOrUpdateHolidayDate(HolidayDateDto holidayDateDto);

}
