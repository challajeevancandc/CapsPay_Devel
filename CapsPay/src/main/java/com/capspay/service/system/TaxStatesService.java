package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.TaxStatesDto;

public interface TaxStatesService {
	
	List<TaxStatesDto> getAllTaxStatesValues() throws Exception;
	
	List<TaxStatesDto> saveOrUpdateTaxState(List<TaxStatesDto> taxStateDtoList) throws Exception;
	
	

}
