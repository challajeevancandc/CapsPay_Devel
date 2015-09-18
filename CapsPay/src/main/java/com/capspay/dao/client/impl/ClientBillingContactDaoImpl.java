package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientBillingContactDao;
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

	/**
	 * Get Client Billing Contact list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<ClientBillingContact> getClientBillingContactList(Long clientId) {
		logger.info("ClientBillingContactDaoImpl -> getClientBillingContactList");
		List<ClientBillingContact> clientBillingContactList = new ArrayList<ClientBillingContact>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ClientBillingContact.GET_CLIENT_BILLING_CONTACT_LIST_BY_CLIENT);
			resultQuery.setParameter("clientId", clientId);
			clientBillingContactList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBillingContactList;
	}
	
	/**
	 * saving or update Client Billing Contact data to database .
	 */
	@Override
	public ClientBillingContact saveOrUpdateClientBillingContact(ClientBillingContact clientBillingContact) {
		logger.info("ClientBillingContactDaoImpl -> saveOrUpdateClientBillingContact");
		try {
			clientBillingContact = entityManager.merge(clientBillingContact);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBillingContact;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
