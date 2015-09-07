package com.capspay.dao.client.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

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
	public List<Client> getClientsComboList(Long ideor) {
		logger.info("ClientsDaoIpml -> getClientsComboList");
		try {
			return entityManager.createNamedQuery(Client.GET_ALL_CLIENTS_FOR_COMBO).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
