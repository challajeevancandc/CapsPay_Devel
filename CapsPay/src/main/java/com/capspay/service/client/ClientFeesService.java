package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientFeesDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;

public interface ClientFeesService {
	
	List<ClientFeesDto> getClientFeesList(Integer clientId) throws Exception;
	
	ClientFeesDto saveOrUpdateClientFees(ClientFeesDto clientFeesDto) throws Exception; 
	
	ClientFeesDto getclientDetails(Integer feeTypeId, String effectiveDate, Integer clientId) throws Exception;
	
	List<RulesEffectiveDateComboDto> getClientFeeEffectiveDateList(Integer feeTypeId, Integer clientId) throws Exception;	

}
