package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientContractDto;
import com.capspay.model.client.ClientContract;

public interface ClientContractDao {
	
	List<ClientContractDto> getClientContractsList(Integer clientId);
	
	ClientContract saveOrUpdateClientContracts(ClientContract clientContract);
	
	Integer checkTargetClientContracts(ClientContractDto clientContractDto);
	
	void deleteTargetClientContracts(Integer copyToClientId);

	void copyClientContracts(ClientContractDto clientContractDto);
	
	Integer checkDuplicate(Integer clientId, Integer contractId);

	void deleteclientContracts(List<ClientContractDto> clientContractDto);

	List<String> getContractWorkLocatList(Integer clientParentId,Integer clientId,Integer projectId,String searchString);

}
