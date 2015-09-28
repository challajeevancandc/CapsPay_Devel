package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientCoordinators;

public interface ClientCoordinatorDao {

List<ClientCoordinators> getClientCoordinatorsList(Long clientId);
	
ClientCoordinators saveOrUpdateClientCoordinators(ClientCoordinators clientCoordinators);
}
