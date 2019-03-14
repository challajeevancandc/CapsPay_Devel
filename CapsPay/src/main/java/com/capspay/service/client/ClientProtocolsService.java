package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientProtocolsDto;

public interface ClientProtocolsService {

	/**
	 * @param clientId
	 * @return
	 * @throws Exception
	 */
	public List<ClientProtocolsDto> getClientProtocolsDetails(Long clientId) throws Exception;
	
	/**
	 * @param clientProtocolsDto
	 * @return
	 * @throws Exception
	 */
	 public ClientProtocolsDto saveOrUpdateClientProtocols(ClientProtocolsDto clientProtocolsDto) throws Exception;
}
