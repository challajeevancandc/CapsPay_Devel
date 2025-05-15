package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientContractDto;

public interface ClientContractService {
	
	List<ClientContractDto> getClientContractsList(Integer clientId) throws Exception;
	
	ClientContractDto saveOrUpdateClientContracts(ClientContractDto clientContractDto) throws Exception;
	
	ClientContractDto checkTargetClientContracts(ClientContractDto clientContractDto) throws Exception;

	ClientContractDto copyClientContracts(ClientContractDto clientContractDto) throws Exception;

	String deleteclientContracts(List<ClientContractDto> clientContractDto);

	List<String> getContractWorkLocatList(Integer clientParentId,Integer clientId,Integer projectId,String searchString);
	
}
