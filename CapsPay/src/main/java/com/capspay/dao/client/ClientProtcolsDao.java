package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientProtocolsDto;
import com.capspay.model.client.ClientProtocols;


public interface ClientProtcolsDao {

	public List<ClientProtocolsDto> getClientProtocolsList(Long clientId);
	
	public ClientProtocols saveClientProtocols(ClientProtocols clientProtocols);

	public Integer getExistingClientProtocol(Integer clientId);
}