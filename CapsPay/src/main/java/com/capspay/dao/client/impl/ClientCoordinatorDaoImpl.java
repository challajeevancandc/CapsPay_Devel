package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientCoordinatorDao;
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
	@SuppressWarnings("unchecked")
	public List<ClientCoordinator> getClientCoordinatorList(final Long clientId) {
		logger.info("ClientCoordinatorDaoIpml -> getClientsComboList");
		List<ClientCoordinator> clientCoordinatorList = new ArrayList<ClientCoordinator>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ClientCoordinator.GET_CLIENT_COORDINATOR_LIST);
			
			
			resultQuery.setParameter("clientId", clientId);
			clientCoordinatorList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientCoordinatorList;
		
	}
	
//	public List<Object[]> getClientCoordinatorList(Long clientId) {
//		logger.info("ClientCoordinatorDaoImpl -> getClientCoordinatorList");
//		List<Object[]> clientCoordinatorList = new ArrayList<Object[]>();
//		try {
//			Query resultQuery = entityManager.createNativeQuery("SELECT "
//					+ "t1.coordinator_id AS clientCoOrdinatorId, "
//					+ "t3.idClient AS clientId, "
//					+ "t3.Client_Name AS clientName, "
//					+ "t2.idSecurity_user AS userId, "
//					+ "CONCAT(t2.last_name,' ',t2.first_name) AS ClientCoOrdinatorName, "
//					+ "t1.deleted AS deleted, "
//					+ "t1.update_user AS updateUser "
//					+ "FROM cl_client_coordinators t1 "
//						+ "INNER JOIN sys_security_user t2 ON t1.coordinator_user_id=t2.idSecurity_user AND	t2.deleted=0 "
//						+ "INNER JOIN cl_client t3 ON t1.client_id=t3.idClient AND t3.deleted=0	AND t1.deleted=0 "
//					+ "WHERE "
//						+ "t3.idClient=:clientId ");
//			resultQuery.setParameter("clientId", clientId);
//			clientCoordinatorList =  resultQuery.getResultList();
//		} catch (Exception e) {
//			e.printStackTrace();
//		}
//		return clientCoordinatorList;
//	}
	
	/**
	 * saving or update Client Coordinators data to database .
	 */
	@Override
	public ClientCoordinator saveOrUpdateClientCoordinator(ClientCoordinator clientCoordinator) {
		logger.info("ClientCoordinatorDaoImpl -> saveOrUpdateClientCoordinator");
		try {
			clientCoordinator = entityManager.merge(clientCoordinator);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientCoordinator;
	}
	
	/**
	 * Get ClientCoordinator list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() {
		List<UserClientCoordinatorComboDto> clientCoordinatorComboList = new ArrayList<UserClientCoordinatorComboDto>();
		logger.info("ClientCoordinatorsDaoImpl -> getClientCoordinatorComboList");
		try {
			/*Query resultQuery = entityManager.createNamedQuery(User.GET_CLIENT_COORDINATOR_COMBO_LIST);
			clientCoordinatorComboList =  resultQuery.getResultList();*/
			
			clientCoordinatorComboList = sessionTemplate.selectList("userSqlMap.getClientCoordinatorComboList");
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientCoordinatorComboList;
	}
	
	/**
	 * Get User information based upon securityUserId
	 */
	
	@Override
	public User getUserById(final Long securityUserId){
		logger.info("ClientCoordinatorsDaoImpl -> getUserById");
		User user = new User();
		try {
			user = (User)entityManager.find(User.class, securityUserId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return user;
	}
	
	/**
	 * Get Client information based upon clientId
	 */
	
	@Override
	public Client getClientById(final Long clientId){
		logger.info("ClientCoordinatorsDaoImpl -> getClientById");
		Client client = new Client();
		try {
			client = (Client)entityManager.find(Client.class, clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return client;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
