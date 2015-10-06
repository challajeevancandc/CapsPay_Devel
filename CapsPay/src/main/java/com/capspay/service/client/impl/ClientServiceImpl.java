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
import com.capspay.dto.combo.ClientDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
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
	ClientDao clientDao;

	/**
	 * To get the Clients list for Clients combo in header - Clients
	 */

	@Override
	public List<ClientHeaderComboDto> getClientHeaderComboList(Long eorId, Long clientId, String clientName) {
		logger.info("ClientServiceImpl -> getClientHeaderComboList");
		if (clientId == null) {
			clientId = 0L;
		}
		if (clientName == null) {
			clientName = "%";
		} else {
			clientName = "%"+clientName.trim()+"%";
		}
		List<ClientHeaderComboDto> clientHeaderComboDto = clientDao.getClientHeaderComboList(eorId, clientId, clientName);
		return clientHeaderComboDto;
	}

	@Override
	public List<ClientDto> getClientLists(final Long eorId, final String filterParam, final String sortOrder, final int offset) {
		logger.info("ClientServiceImpl -> getClientsComboList");
		List<Client> clientResultList = this.clientDao.getClientList(eorId, filterParam, sortOrder, offset);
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
		logger.info("ClientServiceImpl -> getCurrentClientDetailByClientId");
		return clientDao.getCurrentClientDetailByClientId(clientId);
//		return null;
	}

	public void setClientDao(ClientDao clientDao) {
		this.clientDao = clientDao;
	}

}
