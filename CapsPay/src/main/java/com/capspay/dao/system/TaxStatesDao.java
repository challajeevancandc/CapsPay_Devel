package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.TaxStatesDto;
import com.capspay.model.common.State;
import com.capspay.model.system.TaxStates;

public interface TaxStatesDao {
	
	List<TaxStatesDto> getAllTaxStatesValues();

	State saveOrUpdateTaxState(State taxState);

}
