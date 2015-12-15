package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientTruckLoadingDateDto;

public interface ClientTruckLoadingDateService {

	List<ClientTruckLoadingDateDto> getClientTruckLoadingDateList(Integer clientId, Integer yearKey) throws Exception;

	ClientTruckLoadingDateDto saveOrUpdateClientTruckLoadingDate(ClientTruckLoadingDateDto clientTruckLoadingDateDto) throws Exception;
}
