package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientOtPremiumMultiplierDao;
import com.capspay.model.client.ClientOtPremiumMultiplier;
/**
 * DB layer for cl_client_ot_prem_mult(ClientOtPremiumMultiplier) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ClientOtPremiumMultiplierDaoImpl implements ClientOtPremiumMultiplierDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientOtPremiumMultiplierDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Client Truck Loading Date list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<ClientOtPremiumMultiplier> getClientOtPremiumMultiplierList(Long clientId, Integer otPremiumBasedOn) {
		logger.info("ClientOtPremiumMultiplierDaoImpl -> getClientOtPremiumMultiplierList");
		List<ClientOtPremiumMultiplier> clientOtPremiumMultiplierList = new ArrayList<ClientOtPremiumMultiplier>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ClientOtPremiumMultiplier.GET_CLIENT_OT_PREMIUM_MULTIPLIER_LIST_BY_OT);
			resultQuery.setParameter("clientId", clientId);
			resultQuery.setParameter("otPremiumBasedOn", otPremiumBasedOn);
			clientOtPremiumMultiplierList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientOtPremiumMultiplierList;
	}
	
	/**
	 * saving or update Client Truck Loading Date data to database .
	 */
	@Override
	public ClientOtPremiumMultiplier saveOrUpdateClientOtPremiumMultiplier(ClientOtPremiumMultiplier clientOtPremiumMultiplier) {
		logger.info("ClientOtPremiumMultiplierDaoImpl -> saveOrUpdateClientOtPremiumMultiplier");
		try {
			clientOtPremiumMultiplier = entityManager.merge(clientOtPremiumMultiplier);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientOtPremiumMultiplier;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
