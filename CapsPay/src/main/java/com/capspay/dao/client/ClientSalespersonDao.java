package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientSalesperson;
import com.capspay.model.setup.Salesperson;

public interface ClientSalespersonDao {
	
	List<ClientSalesperson> getClientSalespersonList(final Integer clientId);

	ClientSalesperson saveOrUpdateClientSalesperson(ClientSalesperson clientSalesperson);
	
	Salesperson getSalespersonById(final Integer salespersonId);
}
