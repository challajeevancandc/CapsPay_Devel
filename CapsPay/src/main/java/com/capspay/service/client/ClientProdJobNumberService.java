package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientProdJobNumberDto;

public interface ClientProdJobNumberService {
	
	List<ClientProdJobNumberDto> getClientProdJobNumberList(final Integer clientId) throws Exception;

	ClientProdJobNumberDto saveOrUpdateClientProdJobNumber(ClientProdJobNumberDto clientProdJobNumberDto) throws Exception;
	
	List<ClientProdJobNumberDto> getClientProdJobNumberComboList(Integer clientId) throws Exception;

	List<ClientProdJobNumberDto> getClientProdJobNumberComboListForTimecard(Integer clientId, Integer projectId, Integer batchId) throws Exception;
	
	List<ClientProdJobNumberDto> getClientProdJobNumberSearchList(Integer clientId, String productionJobNumber, String productionJobNumberDescription) throws Exception;
}
