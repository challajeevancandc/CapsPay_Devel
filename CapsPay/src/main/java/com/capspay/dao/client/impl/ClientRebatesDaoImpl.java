package com.capspay.dao.client.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientRebatesDao;
import com.capspay.dto.client.ClientRebatesDto;
import com.capspay.model.client.ClientRebates;

/**
 * DB layer for cl_client_rebates(ClientRebates) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ClientRebatesDaoImpl implements ClientRebatesDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientRebatesDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<ClientRebatesDto> getClientRebatesList(Integer clientId) {
		logger.info("ClientRebatesDaoImpl -> getClientRebatesList");
		return sessionTemplate.selectList("clientRebatesSqlMap.getClientRebatesList", clientId);
	}
	
	@Override
	public ClientRebates saveOrUpdateClientRebates(ClientRebates clientRebates) {
		logger.info("ClientRebatesDaoImpl -> saveOrUpdateClientRebates");
		clientRebates = entityManager.merge(clientRebates);
		return clientRebates;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
