package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.Client;

public interface ClientDao {
	
	List<Client> getClientsComboList(Long eorId);

	List<Client> getClientList(Long eorId, String filterParam, String sortOrder, int offset);
	
	List<Object[]> getCurrentClientDetailByClientId(final Long clientId);
	
}
