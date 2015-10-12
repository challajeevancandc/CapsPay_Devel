package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientBenefitGroup;
import com.capspay.model.setup.BenefitGroup;

public interface ClientBenefitGroupDao {
	
	List<ClientBenefitGroup> getClientBenefitGroupList(final Long clientId);

	ClientBenefitGroup saveOrUpdateClientBenefitGroup(ClientBenefitGroup clientBenefitGroup);

	BenefitGroup getBenefitGroupById(final Long benefitGroupId);
}
