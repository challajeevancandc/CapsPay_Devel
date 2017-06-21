package com.capspay.dao.client.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientEmployeeSickTimeAccrualDao;
import com.capspay.dto.client.ClientEmployeeSickTimeAccrualDto;
import com.capspay.model.client.ClientEmployeeSickTimeAccrual;

@Repository
public class ClientEmployeeSickTimeAccrualDaoImpl implements ClientEmployeeSickTimeAccrualDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientEmployeeSickTimeAccrualDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Client Employee Sick Time Accrual list 
	 */
	@Override
	public List<ClientEmployeeSickTimeAccrualDto> getClientEmployeeSickTimeAccrualList(Integer clientId) {
		logger.info("ClientEmployeeSickTimeAccrualDaoImpl -> getClientEmployeeSickTimeAccrualList");
		return sessionTemplate.selectList("clientEmployeeSickTimeAccrualSqlMap.getClientEmployeeSickTimeAccrualList", clientId);
	}
	
	@Override
	public ClientEmployeeSickTimeAccrual saveOrUpdateClientEmployeeSickTimeAccrual(ClientEmployeeSickTimeAccrual clientEmployeeSickTimeAccrual) {
		logger.info("ClientEmployeeSickTimeAccrualDaoImpl -> saveOrUpdateClientEmployeeSickTimeAccrual");
		clientEmployeeSickTimeAccrual = entityManager.merge(clientEmployeeSickTimeAccrual);
		return clientEmployeeSickTimeAccrual;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
