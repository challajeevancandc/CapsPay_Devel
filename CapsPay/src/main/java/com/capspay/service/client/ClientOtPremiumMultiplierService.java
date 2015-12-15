package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientOtPremiumMultiplierDto;

public interface ClientOtPremiumMultiplierService {

	List<ClientOtPremiumMultiplierDto> getClientOtPremiumMultiplierList(Integer clientId, Integer otPremiumBasedOn) throws Exception;

	ClientOtPremiumMultiplierDto saveOrUpdateClientOtPremiumMultiplier(ClientOtPremiumMultiplierDto clientOtPremiumMultiplierDto) throws Exception;
}
