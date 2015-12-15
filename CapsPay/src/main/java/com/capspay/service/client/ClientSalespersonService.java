package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientSalespersonDto;

public interface ClientSalespersonService {

	List<ClientSalespersonDto> getClientSalespersonList(final Integer clientId) throws Exception;

	ClientSalespersonDto saveOrUpdateClientSalesperson(ClientSalespersonDto clientSalespersonDto)throws Exception;
}
