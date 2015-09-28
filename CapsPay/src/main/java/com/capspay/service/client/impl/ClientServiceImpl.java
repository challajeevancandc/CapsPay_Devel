package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientDao;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientDto;
import com.capspay.model.client.Client;
import com.capspay.service.client.ClientService;

/**
 * This service class performs CRUD operation for the cl_client(Clients) table
 * 
 * @author svangara
 * 
 */

@Service(value = "clientService")
@Transactional
public class ClientServiceImpl implements ClientService {

	private static final Logger logger = LoggerFactory.getLogger(ClientServiceImpl.class);

	@Autowired
	ClientDao clientsDao;

	/**
	 * To get the Clients list for Clients combo in header - Clients
	 */

	@Override
	public List<ClientComboDto> getClientComboList(final Long eorId, final String searchParam) {
		logger.info("ClientsServiceImpl -> getClientsComboList");
		List<Client> clientComboResultList = this.clientsDao.getClientsComboList(eorId);
		List<ClientComboDto> clientsComboDtoList = new ArrayList<ClientComboDto>();
		if (clientsComboDtoList != null && clientsComboDtoList.isEmpty()) {
			for (Client clients : clientComboResultList) {
				ClientComboDto clientsComboDto = new ClientComboDto();
				clientsComboDto.setClientId(clients.getClientId());
				clientsComboDto.setClientName(clients.getClientName());
				clientsComboDto.setAmCustomerNum(clients.getAmCustomerNum());
				clientsComboDto.setTrackingKeySetId(clients.getTrackingKeySetId());
				clientsComboDtoList.add(clientsComboDto);
			}
		}
		return clientsComboDtoList;
	}

	@Override
	public List<ClientDto> getClientLists(final Long eorId, final String filterParam, final String sortOrder, final int offset) {
		logger.info("ClientsServiceImpl -> getClientsComboList");
		List<Client> clientResultList = this.clientsDao.getClientsComboList(eorId);
		List<ClientDto> clientsDtoList = new ArrayList<ClientDto>();
		if (clientsDtoList != null && clientsDtoList.isEmpty()) {
			for (Client client : clientResultList) {
				ClientDto clientDto = new ClientDto();
				BeanUtils.copyProperties(client, clientDto);
				clientsDtoList.add(clientDto);
			}
		}
		return clientsDtoList;
	}
	
	@Override
	public List<Object[]> getCurrentClientDetailByClientId(final Long clientId) {
		logger.info("ClientsServiceImpl -> getCurrentClientDetailByClientId");
		return clientsDao.getCurrentClientDetailByClientId(clientId);
//		return null;
	}

	public void setClientsDao(final ClientDao clientsDao) {
		this.clientsDao = clientsDao;
	}
}
