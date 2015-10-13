package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;

public interface ClientFringeMappingService {
	
	List<ClientFringeMappingDto> getAllClientFringeMappingList(Long clientId, Long fringeRuleId) throws Exception; 
	
	List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Long fringeRuleId) throws Exception;
	
	ClientFringeMappingDto saveOrUpdateClientFringeMapping(ClientFringeMappingDto clientFringeMappingDto) throws Exception;
	

}
