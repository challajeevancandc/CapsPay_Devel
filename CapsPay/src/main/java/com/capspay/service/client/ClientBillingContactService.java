package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientBillingContactDto;

public interface ClientBillingContactService {

	List<ClientBillingContactDto> getClientBillingContactList(Long clientId);

	ClientBillingContactDto saveOrUpdateClientBillingContact(ClientBillingContactDto clientBillingContactDto);
}
