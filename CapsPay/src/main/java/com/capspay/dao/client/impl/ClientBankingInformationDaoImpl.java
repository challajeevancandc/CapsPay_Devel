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

import com.capspay.dao.client.ClientBankingInformationDao;
import com.capspay.dto.client.ClientBankingInformationDto;
import com.capspay.model.client.ClientBankingInformation;
/**
 * DB layer for client_bank(ClientBankingInformation) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ClientBankingInformationDaoImpl implements ClientBankingInformationDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientBankingInformationDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * Get Client Banking Information list
	 */
	@Override
	public List<ClientBankingInformationDto> getClientBankingInformationList(Integer clientId) {
		logger.info("ClientBankingInformationDaoImpl -> getClientBankingInformationList");
		return sessionTemplate.selectList("clientBankingInformationSqlMap.getClientBankingInformationList", clientId);
	}
	
	/**
	 * saving or update Client Banking Information data to database .
	 */
	@Override
	public ClientBankingInformation saveOrUpdateClientBankingInformation(ClientBankingInformation clientBankingInformation) {
		logger.info("ClientBankingInformationDaoImpl -> saveOrUpdateClientBankingInformation");
		clientBankingInformation = entityManager.merge(clientBankingInformation);
		return clientBankingInformation;
	}

	@Override
	public Integer clientACHDebitUpdate(Integer clientId, Integer isACHDebitConsolidateToOneTransaction, Integer isACHDebitSpecialRequirements, String achDebitNotes) {
		logger.info("ClientBankingInformationDaoImpl -> clientACHDebitUpdate");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("isACHDebitConsolidateToOneTransaction", isACHDebitConsolidateToOneTransaction);
		params.put("isACHDebitSpecialRequirements", isACHDebitSpecialRequirements);
		params.put("achDebitNotes", achDebitNotes);
		return sessionTemplate.update("clientBankingInformationSqlMap.clientACHDebitUpdate", params);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
