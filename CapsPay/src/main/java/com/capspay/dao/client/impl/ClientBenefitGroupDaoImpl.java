package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientBenefitGroupDao;
import com.capspay.model.client.ClientBenefitGroup;

@Repository
public class ClientBenefitGroupDaoImpl implements ClientBenefitGroupDao{
	
	private static final Logger logger = LoggerFactory.getLogger(ClientDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * Get Clients list for combo
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ClientBenefitGroup> getClientBenefitGroupList(final Long clientId) {
		logger.info("ClientBenefitGroupDaoIpml -> getClientsComboList");
		List<ClientBenefitGroup> clientBenefitGroupList = new ArrayList<ClientBenefitGroup>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ClientBenefitGroup.GET_CLIENT_PROD_JOB_NUM_LIST);
			//resultQuery.setMaxResults(offset);
			resultQuery.setParameter("clientId", clientId);
			clientBenefitGroupList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBenefitGroupList;
		
	}
	
	@Override
	public ClientBenefitGroup saveOrUpdateClientBenefitGroup(ClientBenefitGroup clientBenefitGroup){
		logger.info("ClientBenefitGroupDaoImpl -> saveOrUpdateClientBenefitGroup");
		try {
			clientBenefitGroup = entityManager.merge(clientBenefitGroup);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBenefitGroup;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	

}
