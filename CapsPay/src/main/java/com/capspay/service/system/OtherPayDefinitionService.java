package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.OtherPayDefinitionComboDto;
import com.capspay.dto.system.OtherPayDefinitionDto;

public interface OtherPayDefinitionService { 
	
	List<OtherPayDefinitionDto> getOtherPayDefinitionList() throws Exception;
	
	OtherPayDefinitionDto saveOrUpdateOtherPayDefinition(OtherPayDefinitionDto otherPayDefinitionDto) throws Exception;
	
	List<OtherPayDefinitionComboDto> getOtherPayDefinitionComboList() throws Exception;
	
}
