package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.HolidayDefinitionComboDto;
import com.capspay.dto.system.HolidayDefinitionDto;

public interface HolidayDefinitionService {

	List<HolidayDefinitionDto> getAllHolidayDetails();

	HolidayDefinitionDto addHolidayDefinition(
			HolidayDefinitionDto holidayDefinitionDto);
	
	List<HolidayDefinitionComboDto> getHolidayDefinitionComboList(String filterParam);
}
