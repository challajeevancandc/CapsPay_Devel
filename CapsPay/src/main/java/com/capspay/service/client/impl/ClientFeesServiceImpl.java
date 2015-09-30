package com.capspay.service.client.impl;

import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.capspay.dao.client.ClientFeesDao;
import com.capspay.model.client.ClientFees;
import com.capspay.service.client.ClientFeesService;

@Service(value = "clientFeesService")
@Transactional
public class ClientFeesServiceImpl implements ClientFeesService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFeesServiceImpl.class);
	
	@Autowired
	ClientFeesDao clientFeesDao;

	/**
	 * gets all Client Fees list of client section(admin)
	 */
	
	@Override
	public List<ClientFees> getClientFeesList(Long clientId) {
		logger.info("ClientFeesServiceImpl -> getClientFeesList");
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 * 
	 */

	@Override
	public ClientFees saveOrUpdateClientFees(ClientFees clientFees) {
		logger.info("ClientFeesServiceImpl -> saveOrUpdateClientFees");
		return clientFees;
	}

}
