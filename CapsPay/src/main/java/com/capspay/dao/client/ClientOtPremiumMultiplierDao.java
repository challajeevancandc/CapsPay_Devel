package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientOtPremiumMultiplierDto;
import com.capspay.model.client.ClientOtPremiumMultiplier;

public interface ClientOtPremiumMultiplierDao {

	List<ClientOtPremiumMultiplierDto> getClientOtPremiumMultiplierList(Integer clientId, Integer otPremiumBasedOn);
	
	ClientOtPremiumMultiplier saveOrUpdateClientOtPremiumMultiplier(ClientOtPremiumMultiplier clientOtPremiumMultiplier);
}