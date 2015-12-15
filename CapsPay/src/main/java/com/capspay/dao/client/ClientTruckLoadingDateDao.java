package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientTruckLoadingDate;

public interface ClientTruckLoadingDateDao {

	List<ClientTruckLoadingDate> getClientTruckLoadingDateList(Integer clientId, Integer yearKey);
	
	ClientTruckLoadingDate saveOrUpdateClientTruckLoadingDate(ClientTruckLoadingDate clientTruckLoadingDate);
}
