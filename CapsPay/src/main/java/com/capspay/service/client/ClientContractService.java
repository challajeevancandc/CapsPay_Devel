package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientContractDto;

public interface ClientContractService {
	
	List<ClientContractDto> getClientContractsList(Long clientId);
	
	ClientContractDto saveOrUpdateClientContracts(ClientContractDto clientContractDto);
	

}
