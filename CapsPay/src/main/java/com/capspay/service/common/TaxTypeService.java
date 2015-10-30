package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.common.TaxTypeDto;

public interface TaxTypeService {
	
	List<TaxTypeDto> getTaxTypeComboList() throws Exception;

}
