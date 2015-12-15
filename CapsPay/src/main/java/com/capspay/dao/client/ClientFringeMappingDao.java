package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.model.client.ClientFringeMapping;

public interface ClientFringeMappingDao {
	
	List<ClientFringeMappingDto> getAllClientFringeMappingList(Integer clientId, Integer fringeRuleId); 
	
	List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Integer fringeRuleId);
	
	ClientFringeMapping saveOrUpdateClientFringeMapping(ClientFringeMapping clientFringeMapping);
	
	Integer checkForDuplicateSet(ClientFringeMappingDto clientFringeMappingDto);
	

}
