package com.capspay.dao.common;

import java.util.List;

import com.capspay.dto.common.TaxTypeDto;

public interface TaxTypeDao {
	
	List<TaxTypeDto> getTaxTypeComboList();
}
