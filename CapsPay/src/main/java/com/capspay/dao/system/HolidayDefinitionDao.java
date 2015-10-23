package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.HolidayDefinitionDto;
import com.capspay.model.system.HolidayDefinition;

public interface HolidayDefinitionDao {

	List<HolidayDefinitionDto> getAllHolidayDetails();

	HolidayDefinition saveOrUpdateHolidayDefinition(HolidayDefinition holidayDefinition);
	
	List<HolidayDefinition> getHolidayDefinitionComboList(String filterParam);
}
