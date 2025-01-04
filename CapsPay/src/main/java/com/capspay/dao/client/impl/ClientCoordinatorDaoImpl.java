package com.capspay.dao.client.impl;

import java.util.Collections;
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
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientCoordinator;
import com.capspay.model.security.User;

@Repository
public class ClientCoordinatorDaoImpl implements ClientCoordinatorDao {
	private static final Logger logger = LoggerFactory.getLogger(ClientCoordinatorDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;
	
	
	/**
	 * Get Client Coordinators list
	 */
	@Override
	public List<ClientCoordinatorDto> getClientCoordinatorList(final Integer clientId) {
		logger.info("ClientCoordinatorDaoIpml -> getClientsComboList");
		return sessionTemplate.selectList("clientCoordinatorSqlMap.getClientCoordinatorList", clientId);
	}
	
	/**
	 * saving or update Client Coordinators data to database .
	 */
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public ClientCoordinator saveOrUpdateClientCoordinator(ClientCoordinator clientCoordinator) {
		logger.info("ClientCoordinatorDaoImpl -> saveOrUpdateClientCoordinator");
		return entityManager.merge(clientCoordinator);
	}
	
	/**
	 * Get ClientCoordinator list for combo
	 */

	@Override
	public List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() {
		logger.info("ClientCoordinatorsDaoImpl -> getClientCoordinatorComboList");
		return sessionTemplate.selectList("userSqlMap.getClientCoordinatorComboList");
	}
	
	/**
	 * Get User information based upon securityUserId
	 */
	
	@Override
	public User getUserById(final Integer securityUserId){
		logger.info("ClientCoordinatorsDaoImpl -> getUserById");
		return entityManager.find(User.class, securityUserId);
	}
	
	/**
	 * Get Client information based upon clientId
	 */
	
	@Override
	public Client getClientById(final Integer clientId){
		logger.info("ClientCoordinatorsDaoImpl -> getClientById");
		return entityManager.find(Client.class, clientId);
	}
	
	/**
	 * To check Duplicate Coordinator
	 */
	@Override
	public Integer checkDuplicateCoOrdinator(Integer clientId, Integer securityUserId) {
		logger.info("ClientCoordinatorsDaoImpl -> checkDuplicateCoOrdinator");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("securityUserId", securityUserId);
		return sessionTemplate.selectOne("clientCoordinatorSqlMap.checkDuplicateCoOrdinator", params);
	}	
	
	@Override
	public List<ClientCoordinatorDto> getClientCoordinatorComboWorkList(final Integer eorId) {
		logger.info("ClientCoordinatorDaoIpml -> getClientCoordinatorComboWorkList");
		return sessionTemplate.selectList("clientCoordinatorSqlMap.getClientCoordinatorComboWorkList", eorId);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public Integer checkIsClientOnboardedToStudioPlus(Integer clientId) throws Exception {
		return sessionTemplate.selectOne("clientCoordinatorSqlMap.checkIsClientOnboardedToStudioPlus", clientId);
	}

	@Override
	public List<StudioPlusClientCoordinatorDto> getStudioPlusClientCoordinatorList(final Integer securityUserId)
			throws Exception {
		logger.info("ClientDaoImpl -> getStudioPlusClientCoordinatorList");
		return sessionTemplate.selectList("clientCoordinatorSqlMap.getStudioPlusClientCoordinatorList", securityUserId);
	}
	
	@Override
	public List<Integer> getStudioPlusCoordinatorsList(Integer clientId){
		logger.info("ClientCoordinatorsDaoImpl -> getStudioPlusCoordinatorsList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		return sessionTemplate.selectList("clientCoordinatorSqlMap.getStudioPlusCoordinatorsList", params);	
	}
	
	
	@Override
	public List<ClientCoordinatorDto> getClientCoordinatorListForClient(Integer clientId) {
		logger.info("ClientCoordinatorDaoIpml -> getClientsComboList");
		return sessionTemplate.selectList("clientCoordinatorSqlMap.getClientCoordinatorListForClient", clientId);
	}

	@Override
	public List<Map<String, Object>> getClientCoordDetails(String clientIds) {
		return externalRSessionTemplate.selectList("clientCoordinatorSqlMap.getClientCoordDetails",clientIds);
	}

}
