package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientBenefitGroup;

public interface ClientBenefitGroupDao{
	
	List<ClientBenefitGroup> getClientBenefitGroupList(final Long clientId);

	ClientBenefitGroup saveOrUpdateClientBenefitGroup(ClientBenefitGroup clientBenefitGroup);
}
