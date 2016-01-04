package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientTruckLoadingDateDto;
import com.capspay.model.client.ClientTruckLoadingDate;

public interface ClientTruckLoadingDateDao {

	List<ClientTruckLoadingDateDto> getClientTruckLoadingDateList(Integer clientId, Integer yearKey);
	
	ClientTruckLoadingDate saveOrUpdateClientTruckLoadingDate(ClientTruckLoadingDate clientTruckLoadingDate);
}
