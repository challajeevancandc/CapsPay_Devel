package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientProtocolsDto;

public interface ClientProtocolsService {

	public List<ClientProtocolsDto> getClientProtocolsDetails(Long clientId) throws Exception;
	
	public ClientProtocolsDto saveOrUpdateClientProtocols(ClientProtocolsDto clientProtocolsDto) throws Exception;

	Integer getExistingClientProtocol(Integer clientId) throws Exception;
}