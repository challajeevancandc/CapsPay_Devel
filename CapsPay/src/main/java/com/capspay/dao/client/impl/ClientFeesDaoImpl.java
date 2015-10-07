package com.capspay.dao.client.impl;

import java.util.ArrayList;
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
	
	/*@Autowired
	private SqlSessionTemplate sessionTemplate;*/
	
	/**
	 * gets all Client Fees list of client section(admin)
	 */

	@Override
	public List<ClientFees> getClientFeesList(final Long clientId) {
		logger.info("ClientFeesDaoImpl -> getClientFeesList");
		List<ClientFees> clientFeesList = new ArrayList<ClientFees>();
		try {
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientFeesList;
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

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	/*public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}*/

}
