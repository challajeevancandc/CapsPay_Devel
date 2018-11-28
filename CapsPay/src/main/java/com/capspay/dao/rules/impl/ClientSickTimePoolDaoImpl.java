package com.capspay.dao.rules.impl;

import java.util.ArrayList;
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

import com.capspay.dao.rules.ClientSickTimePoolDao;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientSickTimePoolComboDto;
import com.capspay.dto.rules.ClientSickTimePoolDto;
import com.capspay.model.rules.ClientSickTimePool;

@Repository
public class ClientSickTimePoolDaoImpl implements ClientSickTimePoolDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientSickTimePoolDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ClientSickTimePoolDto> getClientSickTimePoolList(Integer eorId) {
		List<ClientSickTimePoolDto> clientSickTimePoolList = new ArrayList<ClientSickTimePoolDto>();
		logger.info("ClientSickTimePoolDaoImpl -> getClientSickTimePoolList");
		clientSickTimePoolList = sessionTemplate.selectList("clientSickTimePoolSqlMap.getClientSickTimePoolList", eorId);
		return clientSickTimePoolList;
	}

	@Override
	public ClientSickTimePool saveOrUpdateClientSickTimePool(ClientSickTimePool clientSickTimePool) {
		logger.info("ClientSickTimePoolDaoImpl -> saveOrUpdateClientSickTimePool");
		clientSickTimePool = entityManager.merge(clientSickTimePool);
		return clientSickTimePool;
	}

	
	@Override
	public List<ClientSickTimePoolComboDto> getClientSickTimePoolComboList(Integer eorId) {
		logger.info("ClientBillingPoolDaoImpl -> getClientSickTimePoolComboList");
		List<ClientSickTimePoolComboDto> clientSickTimePoolComboList = new ArrayList<ClientSickTimePoolComboDto>();
		clientSickTimePoolComboList = sessionTemplate.selectList("clientSickTimePoolSqlMap.getClientSickTimePoolComboList", eorId);
		return clientSickTimePoolComboList;
	}
	 

	@Override
	public List<ClientComboDto> getSubscribedClientList(final Integer clientSickTimePoolId, final Integer eorId)
			throws Exception {
		Map<String, Integer> params = new HashMap<String, Integer>();
		params.put("eorId", eorId);
		params.put("clientSickTimePoolId", clientSickTimePoolId);
		return sessionTemplate.selectList("clientSickTimePoolSqlMap.getSubscribedClientList", params);
	}

	@Override
	public List<ClientComboDto> getUnSubscribedClientList(final Integer clientSickTimePoolId, final Integer eorId)
			throws Exception {
		Map<String, Integer> params = new HashMap<String, Integer>();
		params.put("eorId", eorId);
		params.put("clientSickTimePoolId", clientSickTimePoolId);
		return sessionTemplate.selectList("clientSickTimePoolSqlMap.getUnSubscribedClientList", params);
	}

	@Override
	public void updatePoolSickTimeClient(String clientIds, Integer clientSickTimePoolId, Integer updateUser) {
		logger.info("ClientSickTimePoolDaoImpl -> updatePoolSickTimeClient");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientIds", clientIds);
		params.put("clientSickTimePoolId", clientSickTimePoolId);
		params.put("updateUser", updateUser);
		if (clientIds != null && !clientIds.isEmpty()) {
			sessionTemplate.update("clientSickTimePoolSqlMap.removeClientSickTimePoolFromClientList", params);
			logger.info("ClientSickTimePoolDaoImpl -> removeClientSickTimePoolFromClientList");
			sessionTemplate.update("clientSickTimePoolSqlMap.updateClientSickTimePoolFromClientList", params);
			logger.info("ClientSickTimePoolDaoImpl -> updateClientSickTimePoolFromClientList");
		}
	}

	@Override
	public void removeAllFromPoolSickTimeClient(Integer clientSickTimePoolId, Integer updateUser) {
		logger.info("ClientBillingPoolDaoImpl -> removeAllFromPoolSickTimeClient");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientSickTimePoolId", clientSickTimePoolId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("clientSickTimePoolSqlMap.removeAllFromPoolSickTimeClient", params);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}