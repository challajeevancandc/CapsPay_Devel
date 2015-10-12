package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.HolidayDefinitionComboDto;
import com.capspay.dto.system.HolidayDefinitionDto;

public interface HolidayDefinitionService {

	List<HolidayDefinitionDto> getAllHolidayDetails() throws Exception;

	HolidayDefinitionDto saveOrUpdateHolidayDefinition(HolidayDefinitionDto holidayDefinitionDto) throws Exception;
	
	List<HolidayDefinitionComboDto> getHolidayDefinitionComboList(String filterParam) throws Exception;
}
