package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientSalesPerson;

public interface ClientSalesPersonDao {
	List<ClientSalesPerson> getClientSalesPersonList(final Long clientId);

	ClientSalesPerson saveOrUpdateClientSalesPerson(ClientSalesPerson clientSalesPerson);
}
