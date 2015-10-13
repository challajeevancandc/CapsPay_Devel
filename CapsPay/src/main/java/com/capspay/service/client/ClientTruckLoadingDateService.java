package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientTruckLoadingDateDto;

public interface ClientTruckLoadingDateService {

	List<ClientTruckLoadingDateDto> getClientTruckLoadingDateList(Long clientId, Integer yearKey) throws Exception;

	ClientTruckLoadingDateDto saveOrUpdateClientTruckLoadingDate(ClientTruckLoadingDateDto clientTruckLoadingDateDto) throws Exception;
}
