package com.capspay.dao.client.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientCoiDao;
import com.capspay.dto.client.ClientCoiDto;
import com.capspay.model.client.ClientCoi;

/**
 * DB layer for cl_client_coi(ClientCoi) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ClientCoiDaoImpl implements ClientCoiDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientCoiDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<ClientCoiDto> getClientCOIList(Integer clientId) {
		logger.info("ClientCoiDaoImpl -> getClientCOIList");
		return sessionTemplate.selectList("clientCoiSqlMap.getClientCOIList", clientId);
	}
	
	@Override
	public ClientCoi saveOrUpdateClientCOI(ClientCoi clientCoi) {
		logger.info("ClientCoiDaoImpl -> saveOrUpdateClientCOI");
		clientCoi = entityManager.merge(clientCoi);
		return clientCoi;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
