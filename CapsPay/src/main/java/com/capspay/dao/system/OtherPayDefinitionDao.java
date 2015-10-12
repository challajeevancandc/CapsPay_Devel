package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.OtherPayDefinitionComboDto;
import com.capspay.dto.system.OtherPayDefinitionDto;
import com.capspay.model.system.OtherPayDefinition;
import com.capspay.model.system.OtherPayScaleRate;

public interface OtherPayDefinitionDao {
	
	List<OtherPayDefinition> getOtherPayDefinitionList();
	
	OtherPayDefinition saveOrUpdateOtherPayDefinition(OtherPayDefinition otherPayDefinition);
	
	List<OtherPayDefinitionComboDto> getOtherPayDefinitionComboList();
	
	OtherPayScaleRate saveOrUpdateOtherPayScaleRate(OtherPayScaleRate otherPayScaleRate);
	
	OtherPayDefinitionDto getOtherPayDefinitionListById(Long otherPayDefinitionId);
}
