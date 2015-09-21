package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientOtPremiumMultiplier;

public interface ClientOtPremiumMultiplierDao {

	List<ClientOtPremiumMultiplier> getClientOtPremiumMultiplierList(Long clientId, Integer otPremiumBasedOn);
	
	ClientOtPremiumMultiplier saveOrUpdateClientOtPremiumMultiplier(ClientOtPremiumMultiplier clientOtPremiumMultiplier);
}