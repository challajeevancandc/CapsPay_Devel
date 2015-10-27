package com.capspay.dao.client.impl;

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

import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dto.client.ClientCoordinatorDto;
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
	
	
	/**
	 * Get Client Coordinators list
	 */
	@Override
//	@SuppressWarnings("unchecked")
	public List<ClientCoordinatorDto> getClientCoordinatorList(final Long clientId) {
		logger.info("ClientCoordinatorDaoIpml -> getClientsComboList");
		List<ClientCoordinatorDto> clientCoordinatorList = new ArrayList<ClientCoordinatorDto>();
		clientCoordinatorList = sessionTemplate.selectList("clientCoordinatorSqlMap.getClientCoordinatorList", clientId);
		return clientCoordinatorList;
	}
	
	/**
	 * saving or update Client Coordinators data to database .
	 */
	@Override
	public ClientCoordinator saveOrUpdateClientCoordinator(ClientCoordinator clientCoordinator) {
		logger.info("ClientCoordinatorDaoImpl -> saveOrUpdateClientCoordinator");
		clientCoordinator = entityManager.merge(clientCoordinator);
		return clientCoordinator;
	}
	
	/**
	 * Get ClientCoordinator list for combo
	 */

	@Override
	public List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() {
		List<UserClientCoordinatorComboDto> clientCoordinatorComboList = new ArrayList<UserClientCoordinatorComboDto>();
		logger.info("ClientCoordinatorsDaoImpl -> getClientCoordinatorComboList");
		clientCoordinatorComboList = sessionTemplate.selectList("userSqlMap.getClientCoordinatorComboList");
		return clientCoordinatorComboList;
	}
	
	/**
	 * Get User information based upon securityUserId
	 */
	
	@Override
	public User getUserById(final Long securityUserId){
		logger.info("ClientCoordinatorsDaoImpl -> getUserById");
		User user = new User();
		user = (User)entityManager.find(User.class, securityUserId);
		return user;
	}
	
	/**
	 * Get Client information based upon clientId
	 */
	
	@Override
	public Client getClientById(final Long clientId){
		logger.info("ClientCoordinatorsDaoImpl -> getClientById");
		Client client = new Client();
		client = (Client) entityManager.find(Client.class, clientId);
		return client;
	}
	
	/**
	 * To check Duplicate Coordinator
	 */
	@Override
	public Integer checkDuplicateCoOrdinator(Long clientId, Long securityUserId) {
		logger.info("ClientCoordinatorsDaoImpl -> checkDuplicateCoOrdinator");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("securityUserId", securityUserId);
		return sessionTemplate.selectOne("clientCoordinatorSqlMap.checkDuplicateCoOrdinator", params);
	}	
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
