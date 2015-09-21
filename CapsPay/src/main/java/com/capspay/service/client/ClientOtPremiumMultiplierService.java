package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientOtPremiumMultiplierDto;

public interface ClientOtPremiumMultiplierService {

	List<ClientOtPremiumMultiplierDto> getClientOtPremiumMultiplierList(Long clientId, Integer otPremiumBasedOn);

	ClientOtPremiumMultiplierDto saveOrUpdateClientOtPremiumMultiplier(ClientOtPremiumMultiplierDto clientOtPremiumMultiplierDto);
}
