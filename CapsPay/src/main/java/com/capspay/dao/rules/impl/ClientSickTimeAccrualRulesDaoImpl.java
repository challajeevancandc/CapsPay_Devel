package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.ClientSickTimeAccrualRulesDao;
import com.capspay.dto.rules.ClientSickTimeAccrualRulesDto;
import com.capspay.model.rules.ClientSickTimeAccrualRules;

/**
 * DB layer for client_sick_time_accrual_rule(ClientSickTimeAccrualRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ClientSickTimeAccrualRulesDaoImpl implements ClientSickTimeAccrualRulesDao {
	private static final Logger logger = LoggerFactory.getLogger(ClientSickTimeAccrualRulesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Client Sick Time Accrual Rules list
	 */
	@Override
	public List<ClientSickTimeAccrualRulesDto> getClientSickTimeAccrualRulesList(Integer clientId) {
		logger.info("ClientSickTimeAccrualRulesDaoImpl -> getSickTimeAccrualRulesList");
		List<ClientSickTimeAccrualRulesDto> clientSickTimeAccrualRulesList = new ArrayList<ClientSickTimeAccrualRulesDto>();
		try {
			clientSickTimeAccrualRulesList = sessionTemplate.selectList("clientSickTimeAccrualRuleSqlMap.getClientSickTimeAccrualRulesList", clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return clientSickTimeAccrualRulesList;
	}

	/**
	 * saving or update Client Sick Time Accrual Rules data to database .
	 */
	@Override
	public ClientSickTimeAccrualRules saveOrUpdateClientSickTimeAccrualRules(ClientSickTimeAccrualRules clientSickTimeAccrualRules) {
		logger.info("ClientSickTimeAccrualRulesDaoImpl -> saveOrUpdateClientSickTimeAccrualRules");
		try {
			clientSickTimeAccrualRules = entityManager.merge(clientSickTimeAccrualRules);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return clientSickTimeAccrualRules;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
