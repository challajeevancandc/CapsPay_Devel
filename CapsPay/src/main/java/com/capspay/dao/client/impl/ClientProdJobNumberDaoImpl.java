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
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientProdJobNumber;
import com.capspay.model.setup.PaymentType;

@Repository
public class ClientProdJobNumberDaoImpl implements ClientProdJobNumberDao{
	private static final Logger logger = LoggerFactory.getLogger(ClientDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * Get Clients list for combo
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ClientProdJobNumber> getClientProdJobNumberList(final Long clientId) {
		logger.info("ClientsDaoIpml -> getClientsComboList");
		List<ClientProdJobNumber> clientProdJobNumberList = new ArrayList<ClientProdJobNumber>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ClientProdJobNumber.GET_CLIENT_PROD_JOB_NUM_LIST);
			//resultQuery.setMaxResults(offset);
			resultQuery.setParameter("clientId", clientId);
			clientProdJobNumberList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientProdJobNumberList;
		
	}
	
	@Override
	public ClientProdJobNumber saveOrUpdateClientProdJobNumber(ClientProdJobNumber clientProdJobNumber){
		logger.info("ClientProdJobNumberDaoImpl -> saveOrUpdateClientProdJobNumber");
		try {
			clientProdJobNumber = entityManager.merge(clientProdJobNumber);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientProdJobNumber;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	

}
