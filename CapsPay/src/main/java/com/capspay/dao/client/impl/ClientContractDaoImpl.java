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

import com.capspay.dao.client.ClientContractDao;
import com.capspay.dto.client.ClientContractDto;
import com.capspay.model.client.ClientContract;

@Repository
public class ClientContractDaoImpl implements ClientContractDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientContractDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Client Contract list 
	 */

	@Override
	public List<ClientContractDto> getClientContractsList(Integer clientId) {
		logger.info("ClientContractDaoImpl -> getClientContractsList");
		return sessionTemplate.selectList("clientContractSqlMap.getClientContractsList", clientId);
	}
	
	/**
	 * Save or update Client Contract
	 */
	@Override
	public ClientContract saveOrUpdateClientContracts(ClientContract clientContract) {
		logger.info("ClientContractDaoImpl -> saveOrUpdateClientContracts");
		return entityManager.merge(clientContract);
	}

	@Override
	public Integer checkTargetClientContracts(ClientContractDto clientContractDto) {
		logger.info("ClientContractDaoImpl -> checkTargetClientContracts");
		return sessionTemplate.selectOne("clientContractSqlMap.checkTargetClientContracts", clientContractDto);
	}

	@Override
	public void deleteTargetClientContracts(Integer copyToClientId) {
		logger.info("ClientContractDaoImpl -> deleteTargetClientContracts");
		sessionTemplate.update("clientContractSqlMap.deleteTargetClientContracts", copyToClientId);
	}
	
	@Override
	public void copyClientContracts(ClientContractDto clientContractDto) {
		logger.info("ClientContractDaoImpl -> copyClientContracts");
		sessionTemplate.insert("clientContractSqlMap.copyClientContracts", clientContractDto);
	}

	@Override
	public Integer checkDuplicate(Integer clientId, Integer contractId) {
		logger.info("ClientContractDaoImpl -> checkDuplicate");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("contractId", contractId);
		return sessionTemplate.selectOne("clientContractSqlMap.checkDuplicate", params);
	}
	@Override
	public void deleteclientContracts(List<ClientContractDto> clientContractDto) {		
		logger.info("ClientContractDaoImpl -> deleteclientContracts");
		sessionTemplate.update("clientContractSqlMap.deleteclientContracts", clientContractDto);
	}


	public List<String> getContractWorkLocatList(Integer clientParentId,Integer clientId,Integer projectId,String searchString) {
		logger.info("ClientContractDaoImpl -> getContractWorkLocatList clientParentId: "+clientParentId+" clientId: "+clientId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientParentId", clientParentId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("searchString", searchString);
		return sessionTemplate.selectList("clientContractSqlMap.getContractWorkLocations", params);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
