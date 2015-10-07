package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.OtherPayDefinitionComboDto;
import com.capspay.dto.system.OtherPayDefinitionDto;

public interface OtherPayDefinitionService { 
	
	List<OtherPayDefinitionDto> getOtherPayDefinitionList();
	
	OtherPayDefinitionDto saveOrUpdateOtherPayDefinition(OtherPayDefinitionDto hireLocationDto);
	
	List<OtherPayDefinitionComboDto> getOtherPayDefinitionComboList();
	
}
