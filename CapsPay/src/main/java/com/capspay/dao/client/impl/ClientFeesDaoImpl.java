package com.capspay.dao.client.impl;

import java.util.List;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;
import com.capspay.dao.client.ClientFeesDao;
import com.capspay.model.client.ClientFees;

@Repository
public class ClientFeesDaoImpl implements ClientFeesDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFeesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * gets all Client Fees list of client section(admin)
	 */

	@Override
	public List<ClientFees> getClientFeesList(Long clientId) {
		logger.info("ClientFeesDaoImpl -> getClientFeesList");
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 * 
	 */

	@Override
	public ClientFees saveOrUpdateClientFees(ClientFees clientFees) {
		logger.info("ClientFeesDaoImpl -> saveOrUpdateClientFees");
		return clientFees;
	}

}
