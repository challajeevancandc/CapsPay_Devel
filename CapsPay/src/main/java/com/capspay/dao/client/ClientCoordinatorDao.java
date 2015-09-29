package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.Client;
import com.capspay.model.client.ClientCoordinator;
import com.capspay.model.security.User;

public interface ClientCoordinatorDao {

	List<ClientCoordinator> getClientCoordinatorList(Long clientId);
//	List<Object[]> getClientCoordinatorList(Long clientId);
		
	ClientCoordinator saveOrUpdateClientCoordinator(ClientCoordinator clientCoordinator);
	
	List<User> getClientCoordinatorComboList();
	
	User getUserById(final Long securityUserId);
	
	Client getClientById(final Long clientId);
}
