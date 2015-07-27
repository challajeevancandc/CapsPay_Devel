package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientsDao;
import com.capspay.dto.combo.ClientsComboDto;
import com.capspay.service.client.ClientsService;

/**
 * This service class performs CRUD operation for the cl_client(Clients) table
 * 
 * @author svangara
 * 
 */

@Service(value = "clientsService")
@Transactional
public class ClientsServiceImpl implements ClientsService {

	private static final Logger logger = LoggerFactory
			.getLogger(ClientsServiceImpl.class);

	@Autowired
	ClientsDao clientsDao;

	/**
	 * To get the Clients list for Clients combo in header - Clients
	 */

	@Override
	public List<ClientsComboDto> getClientsComboList(Long ideor) {
		logger.info("ClientsServiceImpl -> getClientsComboList");
		List<Object[]> clientsArray = this.clientsDao.getClientsComboList(ideor);
		List<ClientsComboDto> clientsComboDtoList = new ArrayList<ClientsComboDto>();
		for (Object[] clients : clientsArray) {
			ClientsComboDto clientsComboDto = new ClientsComboDto();
			clientsComboDto.setId((Long) clients[0]);
			clientsComboDto.setClientName((String) clients[1]);
			clientsComboDto.setAmCustomerNum((String) clients[2]);
			clientsComboDto.setIdTrackingKeySet((Integer) clients[3]);
			clientsComboDtoList.add(clientsComboDto);
		}
		return clientsComboDtoList;
	}

	public void setClientsDao(ClientsDao clientsDao) {
		this.clientsDao = clientsDao;
	}

}
