package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;

public interface ClientCoordinatorService {

	List<ClientCoordinatorDto> getClientCoordinatorList(final Integer clientId) throws Exception;

	ClientCoordinatorDto saveOrUpdateClientCoordinator(ClientCoordinatorDto clientCoordinatorDto) throws Exception;
	
	List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() throws Exception;
	
	List<ClientCoordinatorDto> getClientCoordinatorComboWorkList(final Integer clientId) throws Exception;
}
