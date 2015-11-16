package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.model.client.ClientFringeMapping;

public interface ClientFringeMappingDao {
	
//	List<ClientFringeMapping> getAllClientFringeMappingList(Long clientId, Long fringeRuleId); 
	
	List<ClientFringeMappingDto> getAllClientFringeMappingList(Long clientId, Long fringeRuleId); 
	
	List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Long fringeRuleId);
	
	ClientFringeMapping saveOrUpdateClientFringeMapping(ClientFringeMapping clientFringeMapping);
	
	Integer checkForDuplicateSet(ClientFringeMappingDto clientFringeMappingDto);
	

}
