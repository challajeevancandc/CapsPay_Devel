package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientProdJobNumberDto;
import com.capspay.model.client.ClientProdJobNumber;

public interface ClientProdJobNumberDao {

	List<ClientProdJobNumber> getClientProdJobNumberList(final Integer clientId);

	ClientProdJobNumber saveOrUpdateClientProdJobNumber(ClientProdJobNumber clientProdJobNumber);
	
	List<ClientProdJobNumberDto> getClientProdJobNumberComboList(Integer clientId);
}
