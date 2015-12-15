package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientBillingContactDto;
import com.capspay.model.client.ClientBillingContact;

public interface ClientBillingContactDao {

	List<ClientBillingContactDto> getClientBillingContactList(Integer clientId);
	
	ClientBillingContact saveOrUpdateClientBillingContact(ClientBillingContact clientBillingContact);
	
	List<ClientBillingContactDto> getClientBillingContactComboList(Integer clientId);
}
