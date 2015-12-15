package com.capspay.dao.client.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientOtPremiumMultiplierDao;
import com.capspay.dto.client.ClientOtPremiumMultiplierDto;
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
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * Get Client Truck Loading Date list
	 */
	@Override
	public List<ClientOtPremiumMultiplierDto> getClientOtPremiumMultiplierList(final Integer clientId, final Integer otPremiumBasedOn) {
		logger.info("ClientOtPremiumMultiplierDaoImpl -> getClientOtPremiumMultiplierList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("otPremiumBasedOn", otPremiumBasedOn);
		return sessionTemplate.selectList("clientOtPremiumMultiplierSqlMap.getClientOtPremiumMultiplierList", params);
	}
	
	/**
	 * saving or update Client Truck Loading Date data to database .
	 */
	@Override
	public ClientOtPremiumMultiplier saveOrUpdateClientOtPremiumMultiplier(ClientOtPremiumMultiplier clientOtPremiumMultiplier) {
		logger.info("ClientOtPremiumMultiplierDaoImpl -> saveOrUpdateClientOtPremiumMultiplier");
		clientOtPremiumMultiplier = entityManager.merge(clientOtPremiumMultiplier);
		return clientOtPremiumMultiplier;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
