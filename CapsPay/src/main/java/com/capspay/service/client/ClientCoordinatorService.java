package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.dto.security.UserDto;

public interface ClientCoordinatorService {

	List<ClientCoordinatorDto> getClientCoordinatorList(final Integer clientId) throws Exception;

	ClientCoordinatorDto saveOrUpdateClientCoordinator(ClientCoordinatorDto clientCoordinatorDto) throws Exception;
	
	List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() throws Exception;
	
	List<ClientCoordinatorDto> getClientCoordinatorComboWorkList(final Integer eorId) throws Exception;

	Integer checkIsClientOnboardedToStudioPlus(Integer clientId) throws Exception;

	List<StudioPlusClientCoordinatorDto> getStudioPlusClientCoordinatorList(Integer clientCoordinatorId) throws Exception;
	
	ClientCoordinatorDto saveOrUpdaeStudioPlusCoordinators(Integer clientId, String clientName, Integer updateUser, ClientCoordinatorDto clientCoordinatorDto, StudioPlusClientCoordinatorDto currentCoordinator) throws Exception;

	void sendEmailToCoordinators(StudioPlusClientCoordinatorDto coordinator, String clientName);
	
	public UserDto getUserDetailsById(Integer userId) throws Exception;

	public void sendErrorEmail(String sub, String message);
}
