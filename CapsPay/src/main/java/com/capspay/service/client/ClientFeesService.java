package com.capspay.service.client;

import java.util.List;

import com.capspay.model.client.ClientFees;

public interface ClientFeesService {
	
	List<ClientFees> getClientFeesList(Long clientId);
	
	ClientFees saveOrUpdateClientFees(ClientFees clientFees); 

}
