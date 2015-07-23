package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.dto.rules.FringeTypeDto;

public interface FringeTypeService {

	List<FringeTypeDto> getFringeTypeList();

	FringeTypeDto saveOrUpdateFringeType(FringeTypeDto fringeTypeDto);
	
	List<FringeTypeComboDto> getFringeTypeComboList();
}
