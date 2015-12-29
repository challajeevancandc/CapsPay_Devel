package com.capspay.dao.client.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientSalespersonDao;
import com.capspay.dto.client.ClientSalespersonDto;
import com.capspay.model.client.ClientSalesperson;

@Repository
public class ClientSalespersonDaoImpl implements ClientSalespersonDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientSalespersonDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Client Salesperson list 
	 */
	@Override
	public List<ClientSalespersonDto> getClientSalespersonList(final Integer clientId) {
		logger.info("ClientSalespersonDaoIpml -> getClientSalespersonList");
		return sessionTemplate.selectList("clientSalesPersonSqlMap.getClientSalespersonList", clientId);
	}
	
	/**
	 * Save or update Client Salesperson
	 */
	
	@Override
	public ClientSalesperson saveOrUpdateClientSalesperson(ClientSalesperson clientSalesperson) {
		logger.info("ClientSalespersonDaoImpl -> saveOrUpdateClientSalesperson");
		clientSalesperson = entityManager.merge(clientSalesperson);
		return clientSalesperson;
	}
	
	/**
	 * Get salesperson information based upon salespersonId
	 *//*
	@Override
	public Salesperson getSalespersonById(final Integer salespersonId) {
		logger.info("ClientSalespersonDaoImpl -> getSalespersonById");
		return entityManager.find(Salesperson.class, salespersonId);
	}*/

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
