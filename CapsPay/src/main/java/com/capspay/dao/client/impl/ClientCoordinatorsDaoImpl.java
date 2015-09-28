package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.model.client.ClientCoordinators;

@Repository
public class ClientCoordinatorsDaoImpl implements ClientCoordinatorDao{
	private static final Logger logger = LoggerFactory.getLogger(ClientCoordinatorsDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Client Coordinators list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<ClientCoordinators> getClientCoordinatorsList(Long clientId) {
		logger.info("ClientCoordinatorsDaoImpl -> getClientCoordinatorsList");
		List<ClientCoordinators> ClientCoordinatorsList = new ArrayList<ClientCoordinators>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ClientCoordinators.GET_CLIENT_COORDINATORS_LIST);
			resultQuery.setParameter("clientId", clientId);
			ClientCoordinatorsList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return ClientCoordinatorsList;
	}
	
	/**
	 * saving or update Client Coordinators data to database .
	 */
	@Override
	public ClientCoordinators saveOrUpdateClientCoordinators(ClientCoordinators ClientCoordinators) {
		logger.info("ClientCoordinatorsDaoImpl -> saveOrUpdateClientCoordinators");
		try {
			ClientCoordinators = entityManager.merge(ClientCoordinators);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return ClientCoordinators;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
