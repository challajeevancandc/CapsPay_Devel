package com.capspay.dao.client.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientBillingContactDao;
import com.capspay.dto.client.ClientBillingContactDto;
import com.capspay.model.client.ClientBillingContact;
/**
 * DB layer for cl_client_billing_contact(ClientBillingContact) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ClientBillingContactDaoImpl implements ClientBillingContactDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientBillingContactDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Client Billing Contact list
	 */
	@Override
	public List<ClientBillingContactDto> getClientBillingContactList(Integer clientId) {
		logger.info("ClientBillingContactDaoImpl -> getClientBillingContactList");
		return sessionTemplate.selectList("clientBillingContactSqlMap.getClientBillingContactList", clientId);
	}
	
	/**
	 * saving or update Client Billing Contact data to database .
	 */
	@Override
	public ClientBillingContact saveOrUpdateClientBillingContact(ClientBillingContact clientBillingContact) {
		logger.info("ClientBillingContactDaoImpl -> saveOrUpdateClientBillingContact");
		clientBillingContact = entityManager.merge(clientBillingContact);
		return clientBillingContact;
	}

	@Override
	public List<ClientBillingContactDto> getClientBillingContactComboList(Integer clientId) {
		logger.info("ClientBillingContactDaoImpl -> getClientBillingContactComboList");
		return sessionTemplate.selectList("clientBillingContactSqlMap.getClientBillingContactComboList", clientId);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
