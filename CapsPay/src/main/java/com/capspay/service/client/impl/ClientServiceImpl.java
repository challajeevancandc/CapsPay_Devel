package com.capspay.service.client.impl;

import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientDao;
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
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
	public List<ClientHeaderComboDto> getClientHeaderComboList(Long eorId, Long clientId, String clientName) throws Exception {
		try {
			logger.info("ClientServiceImpl -> getClientHeaderComboList");
			if (clientId == null) {
				clientId = 0L;
			}
			if (clientName == null) {
				clientName = "%";
			} else {
				clientName = "%"+clientName.trim()+"%";
			}
			return clientDao.getClientHeaderComboList(eorId, clientId, clientName);
		} catch(Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ClientDto> getClientLists(final Long eorId, final String filterParam, final String sortOrder, final int offset) throws Exception {
		try {
			logger.info("ClientServiceImpl -> getClientsComboList");
			return this.clientDao.getClientList(eorId, filterParam, sortOrder, offset);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<Object[]> getCurrentClientDetailByClientId(final Long clientId) throws Exception {
		try {
			logger.info("ClientServiceImpl -> getCurrentClientDetailByClientId");
			return clientDao.getCurrentClientDetailByClientId(clientId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setClientDao(ClientDao clientDao) {
		this.clientDao = clientDao;
	}

}
