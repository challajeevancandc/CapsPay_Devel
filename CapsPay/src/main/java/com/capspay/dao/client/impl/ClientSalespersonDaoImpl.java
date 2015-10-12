package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientSalespersonDao;
import com.capspay.model.client.ClientSalesperson;
import com.capspay.model.setup.Salesperson;

@Repository
public class ClientSalespersonDaoImpl implements ClientSalespersonDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientSalespersonDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * Get Clients benefit group list 
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ClientSalesperson> getClientSalespersonList(final Long clientId) {
		logger.info("ClientSalespersonDaoIpml -> getClientSalespersonList");
		List<ClientSalesperson> clientSalespersonList = new ArrayList<ClientSalesperson>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ClientSalesperson.GET_CLIENT_SALES_PERSON_LIST);
			resultQuery.setParameter("clientId", clientId);
			clientSalespersonList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientSalespersonList;
		
	}
	
	/**
	 * Save or update client benefit group
	 */
	
	@Override
	public ClientSalesperson saveOrUpdateClientSalesperson(ClientSalesperson clientSalesperson) {
		logger.info("ClientSalespersonDaoImpl -> saveOrUpdateClientSalesperson");
		try {
			clientSalesperson = entityManager.merge(clientSalesperson);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientSalesperson;
	}
	
	/**
	 * Get salesperson information based upon salespersonId
	 */
	
	@Override
	public Salesperson getSalespersonById(final Long salespersonId) {
		logger.info("ClientSalespersonDaoImpl -> getSalespersonById");
		Salesperson salesperson = new Salesperson();
		try {
			salesperson = (Salesperson)entityManager.find(Salesperson.class, salespersonId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return salesperson;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
