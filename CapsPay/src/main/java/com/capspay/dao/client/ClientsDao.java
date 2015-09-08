package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.Client;

public interface ClientsDao {
	List<Client> getClientsComboList(Long eorId);
}
