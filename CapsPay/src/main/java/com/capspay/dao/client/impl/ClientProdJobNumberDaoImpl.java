package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientProdJobNumberDao;
import com.capspay.model.client.ClientProdJobNumber;

@Repository
public class ClientProdJobNumberDaoImpl implements ClientProdJobNumberDao {
	private static final Logger logger = LoggerFactory.getLogger(ClientDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * Get Clients list for combo
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ClientProdJobNumber> getClientProdJobNumberList(final Long clientId) {
		logger.info("ClientProdJobNumberDaoIpml -> getClientProdJobNumberList");
		List<ClientProdJobNumber> clientProdJobNumberList = new ArrayList<ClientProdJobNumber>();
			Query resultQuery = entityManager.createNamedQuery(ClientProdJobNumber.GET_CLIENT_PROD_JOB_NUM_LIST);
			resultQuery.setParameter("clientId", clientId);
			clientProdJobNumberList =  resultQuery.getResultList();
		    return clientProdJobNumberList;	
	}
	
	@Override
	public ClientProdJobNumber saveOrUpdateClientProdJobNumber(ClientProdJobNumber clientProdJobNumber){
		logger.info("ClientProdJobNumberDaoImpl -> saveOrUpdateClientProdJobNumber");
		clientProdJobNumber = entityManager.merge(clientProdJobNumber);
		return clientProdJobNumber;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	

}
