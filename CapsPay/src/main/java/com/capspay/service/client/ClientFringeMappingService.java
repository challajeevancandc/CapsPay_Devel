package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;

public interface ClientFringeMappingService {
	
	List<ClientFringeMappingDto> getAllClientFringeMappingList(Long clientId, Long fringeRuleId); 
	
	List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Long fringeRuleId);
	
	ClientFringeMappingDto saveOrUpdateClientFringeMapping(ClientFringeMappingDto clientFringeMappingDto);
	

}
