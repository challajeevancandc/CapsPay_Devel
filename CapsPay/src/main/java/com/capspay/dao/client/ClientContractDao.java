package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientContractDto;
import com.capspay.model.client.ClientContract;

public interface ClientContractDao {
	
	List<ClientContractDto> getClientContractsList(Long clientId);
	
	ClientContract saveOrUpdateClientContracts(ClientContract clientContract);
	
	Long checkTargetClientContracts(ClientContractDto clientContractDto);
	
	void deleteTargetClientContracts(Long copyToClientId);

	void copyClientContracts(ClientContractDto clientContractDto);
	
	Integer checkDuplicate(Long clientId, Long contractId);

}
