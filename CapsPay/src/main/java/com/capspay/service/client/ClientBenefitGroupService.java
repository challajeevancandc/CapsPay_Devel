package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientBenefitGroupDto;

public interface ClientBenefitGroupService {

	List<ClientBenefitGroupDto> getClientBenefitGroupList(final Integer clientId) throws Exception;

	ClientBenefitGroupDto saveOrUpdateClientBenefitGroup(ClientBenefitGroupDto clientBenefitGroupDto) throws Exception;
}
