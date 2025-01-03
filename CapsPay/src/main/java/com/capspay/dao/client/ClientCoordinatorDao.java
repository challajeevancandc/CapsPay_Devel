package com.capspay.dao.client;

import java.util.List;
import java.util.Map;

import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientCoordinator;
import com.capspay.model.security.User;

public interface ClientCoordinatorDao {

	List<ClientCoordinatorDto> getClientCoordinatorList(Integer clientId);
	
	ClientCoordinator saveOrUpdateClientCoordinator(ClientCoordinator clientCoordinator);
	
	List<UserClientCoordinatorComboDto> getClientCoordinatorComboList();
	
	User getUserById(final Integer securityUserId);
	
	Client getClientById(final Integer clientId);
	
	Integer checkDuplicateCoOrdinator(Integer clientId, Integer securityUserId);
	
	List<ClientCoordinatorDto> getClientCoordinatorComboWorkList(Integer eorId);
	
	Integer checkIsClientOnboardedToStudioPlus(Integer clientId) throws Exception;
	
	List<StudioPlusClientCoordinatorDto> getStudioPlusClientCoordinatorList(Integer securityUserId) throws Exception;
	
	List<Integer> getStudioPlusCoordinatorsList(Integer clientId);
	
	List<ClientCoordinatorDto> getClientCoordinatorListForClient(Integer clientId);

	List<Map<String, Object>> getClientCoordDetails(String clientIds);
}
