package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.HolidayDefinition;

public interface HolidayDefinitionDao {

	List<HolidayDefinition> getAllHolidayDetails();

	HolidayDefinition saveOrUpdateHolidayDefinition(HolidayDefinition holidayDefinition);
	
	List<HolidayDefinition> getHolidayDefinitionComboList(String filterParam);
}
