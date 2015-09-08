package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientsDao;
import com.capspay.model.client.Client;

/**
 * DB layer for cl_client(Clients) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ClientsDaoImpl implements ClientsDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientsDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * Get Clients list for combo
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<Client> getClientsComboList(Long eorId) {
		logger.info("ClientsDaoIpml -> getClientsComboList");
		List<Client> clientList = new ArrayList<Client>();
		try {
			Query resultQuery = entityManager.createNamedQuery(Client.GET_ALL_CLIENTS_FOR_COMBO);
			resultQuery.setParameter("eorId", eorId);
			clientList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
