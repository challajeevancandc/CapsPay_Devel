package com.capspay.dao.common;

import java.util.List;

import com.capspay.dto.common.TaxTypeDto;

public interface TaxTypeDao {
	
	List<TaxTypeDto> getTaxTypeComboList();
	
	List<TaxTypeDto> getTaxTypeSearchList(String paramType,
			String paramValue, Integer isFederal, Integer isEmployer,
			String state, Integer isState, Integer isLocal,
			Integer excludeBilling, Integer excludeEor);
}
