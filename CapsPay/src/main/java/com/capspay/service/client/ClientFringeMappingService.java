package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;

public interface ClientFringeMappingService {
	
	List<ClientFringeMappingDto> getAllClientFringeMappingList(Integer clientId, Integer fringeRuleId) throws Exception; 
	
	List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Integer fringeRuleId) throws Exception;
	
	ClientFringeMappingDto saveOrUpdateClientFringeMapping(ClientFringeMappingDto clientFringeMappingDto) throws Exception;
	

}
