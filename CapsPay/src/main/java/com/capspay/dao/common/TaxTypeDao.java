package com.capspay.dao.common;

import java.util.List;

import com.capspay.dto.common.TaxTypeDto;
import com.capspay.dto.common.TaxTypeSearchDto;

public interface TaxTypeDao {
	
	List<TaxTypeDto> getTaxTypeComboList();
	
	List<TaxTypeSearchDto> getTaxTypeSearchList(String paramType,
			String paramValue, Integer isFederal, Integer isEmployer,
			String state, Integer isState, Integer isLocal,
			Integer excludeBilling, Integer excludeEor);
}
