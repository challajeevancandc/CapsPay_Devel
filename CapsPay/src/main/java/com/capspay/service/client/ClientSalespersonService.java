package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientSalespersonDto;

public interface ClientSalespersonService {

	List<ClientSalespersonDto> getClientSalespersonList(final Long clientId);

	ClientSalespersonDto saveOrUpdateClientSalesperson(ClientSalespersonDto clientSalespersonDto);
}
