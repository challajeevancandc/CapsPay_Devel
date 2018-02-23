package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientCoiDto;
import com.capspay.model.client.ClientCoi;

public interface ClientCoiDao {

	List<ClientCoiDto> getClientCOIList(Integer clientId);
	
	ClientCoi saveOrUpdateClientCOI(ClientCoi clientCoi);
}
