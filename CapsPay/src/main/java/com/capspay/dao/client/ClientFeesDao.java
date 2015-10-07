package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientFees;

public interface ClientFeesDao {
	
	List<ClientFees> getClientFeesList(Long clientId);
	
	ClientFees saveOrUpdateClientFees(ClientFees clientFees); 

}
