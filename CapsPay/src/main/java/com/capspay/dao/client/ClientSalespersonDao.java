package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientSalespersonDto;
import com.capspay.model.client.ClientSalesperson;

public interface ClientSalespersonDao {
	
	List<ClientSalespersonDto> getClientSalespersonList(final Integer clientId);

	ClientSalesperson saveOrUpdateClientSalesperson(ClientSalesperson clientSalesperson);
	
//	Salesperson getSalespersonById(final Integer salespersonId);
}
