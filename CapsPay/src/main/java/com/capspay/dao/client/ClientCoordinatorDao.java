package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientCoordinatorDto;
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
	
	List<ClientCoordinatorDto> getClientCoordinatorComboWorkList(Integer clientId);
}
