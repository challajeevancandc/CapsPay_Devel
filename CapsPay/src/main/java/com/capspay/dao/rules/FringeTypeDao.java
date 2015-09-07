package com.capspay.dao.rules;

import java.util.List;

import com.capspay.model.rules.FringeType;

public interface FringeTypeDao {

	List<FringeType> getFringeTypeList();

	FringeType saveOrUpdateFringeType(FringeType fringeType);
	
	List<FringeType> getFringeTypeComboList();
}
