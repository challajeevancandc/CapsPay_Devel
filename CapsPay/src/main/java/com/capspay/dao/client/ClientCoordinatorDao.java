package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientCoordinator;
import com.capspay.model.security.User;

public interface ClientCoordinatorDao {

	List<ClientCoordinatorDto> getClientCoordinatorList(Long clientId);
	
	ClientCoordinator saveOrUpdateClientCoordinator(ClientCoordinator clientCoordinator);
	
	List<UserClientCoordinatorComboDto> getClientCoordinatorComboList();
	
	User getUserById(final Long securityUserId);
	
	Client getClientById(final Long clientId);
	
	Integer checkDuplicateCoOrdinator(Long clientId, Long securityUserId);
}
