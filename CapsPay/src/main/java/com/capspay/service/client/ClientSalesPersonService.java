package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientSalesPersonDto;

public interface ClientSalesPersonService {

	List<ClientSalesPersonDto> getClientSalesPersonList(final Long clientId);

	ClientSalesPersonDto saveOrUpdateClientSalesPerson(ClientSalesPersonDto clientSalesPersonDto);
}
