package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientCoiDto;

public interface ClientCoiService {

	List<ClientCoiDto> getClientCOIList(Integer clientId) throws Exception;
	
	ClientCoiDto saveOrUpdateClientCOI(ClientCoiDto clientCoiDto) throws Exception;
}
