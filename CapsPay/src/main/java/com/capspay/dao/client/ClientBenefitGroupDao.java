package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientBenefitGroupDto;
import com.capspay.model.client.ClientBenefitGroup;
import com.capspay.model.setup.BenefitGroup;

public interface ClientBenefitGroupDao {
	
	List<ClientBenefitGroupDto> getClientBenefitGroupList(final Integer clientId);

	ClientBenefitGroup saveOrUpdateClientBenefitGroup(ClientBenefitGroup clientBenefitGroup);

	BenefitGroup getBenefitGroupById(final Integer benefitGroupId);
}
