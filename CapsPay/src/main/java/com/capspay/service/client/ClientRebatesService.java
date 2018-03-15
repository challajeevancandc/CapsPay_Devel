package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientRebatesDto;

public interface ClientRebatesService {

	List<ClientRebatesDto> getClientRebatesList(Integer clientId) throws Exception;
	
	ClientRebatesDto saveOrUpdateClientRebates(ClientRebatesDto clientRebatesDto) throws Exception;
}
