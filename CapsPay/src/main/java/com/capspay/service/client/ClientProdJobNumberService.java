package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientProdJobNumberDto;

public interface ClientProdJobNumberService {
	
	List<ClientProdJobNumberDto> getClientProdJobNumberList(final Long clientId);

	ClientProdJobNumberDto saveOrUpdateClientProdJobNumber(ClientProdJobNumberDto clientProdJobNumberDto);
}
