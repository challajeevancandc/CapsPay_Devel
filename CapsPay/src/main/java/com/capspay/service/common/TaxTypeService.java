package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.common.TaxTypeDto;
import com.capspay.dto.common.TaxTypeSearchDto;

public interface TaxTypeService {
	
	List<TaxTypeDto> getTaxTypeComboList() throws Exception;
	
	List<TaxTypeSearchDto> getTaxTypeSearchList(String paramType,
			String paramValue, Integer isFederal, Integer isEmployer,
			String state, Integer isState, Integer isLocal,
			Integer excludeBilling, Integer excludeEor) throws Exception;
}
