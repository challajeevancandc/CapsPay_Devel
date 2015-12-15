package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientBillingContactDto;

public interface ClientBillingContactService {

	List<ClientBillingContactDto> getClientBillingContactList(Integer clientId) throws Exception;

	ClientBillingContactDto saveOrUpdateClientBillingContact(ClientBillingContactDto clientBillingContactDto) throws Exception;
	
	List<ClientBillingContactDto> getClientBillingContactComboList(Integer clientId) throws Exception;
}
