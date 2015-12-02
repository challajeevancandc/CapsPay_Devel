package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientBillingContactDto;

public interface ClientBillingContactService {

	List<ClientBillingContactDto> getClientBillingContactList(Long clientId) throws Exception;

	ClientBillingContactDto saveOrUpdateClientBillingContact(ClientBillingContactDto clientBillingContactDto) throws Exception;
	
	List<ClientBillingContactDto> getClientBillingContactComboList(Long clientId) throws Exception;
}
