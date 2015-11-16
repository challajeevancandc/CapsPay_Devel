package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.FringeTypeDto;
import com.capspay.model.rules.FringeType;

public interface FringeTypeDao {

	List<FringeTypeDto> getFringeTypeList();

	FringeType saveOrUpdateFringeType(FringeType fringeType);
	
	List<FringeType> getFringeTypeComboList();
}
