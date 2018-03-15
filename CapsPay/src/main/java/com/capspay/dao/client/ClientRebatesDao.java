package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientRebatesDto;
import com.capspay.model.client.ClientRebates;

public interface ClientRebatesDao {

	List<ClientRebatesDto> getClientRebatesList(Integer clientId);
	
	ClientRebates saveOrUpdateClientRebates(ClientRebates clientRebates);
}
