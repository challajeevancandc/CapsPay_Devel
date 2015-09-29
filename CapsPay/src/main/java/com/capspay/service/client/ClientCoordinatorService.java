package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;

public interface ClientCoordinatorService {

	List<ClientCoordinatorDto> getClientCoordinatorList(final Long clientId);
//	List<ClientCoordinatorListDto> getClientCoordinatorList(final Long clientId);

	ClientCoordinatorDto saveOrUpdateClientCoordinator(ClientCoordinatorDto clientCoordinatorDto);
	
	List<UserClientCoordinatorComboDto> getClientCoordinatorComboList();
}
