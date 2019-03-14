package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientProtocolsDto;
import com.capspay.model.client.ClientProtocols;


public interface ClientProtcolsDao {

	/**
	 * @param clientId
	 * @return List<ClientProtocolsDto>
	 */
	public List<ClientProtocolsDto> getClientProtocolsList(Long clientId);
	
	/**
	 * @param clientProtocols
	 * @return ClientProtocols
	 */
	public ClientProtocols saveClientProtocols(ClientProtocols clientProtocols);
}
