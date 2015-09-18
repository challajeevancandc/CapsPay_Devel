package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientBillingContact;

public interface ClientBillingContactDao {

	List<ClientBillingContact> getClientBillingContactList(Long clientId);
	
	ClientBillingContact saveOrUpdateClientBillingContact(ClientBillingContact clientBillingContact);
}
