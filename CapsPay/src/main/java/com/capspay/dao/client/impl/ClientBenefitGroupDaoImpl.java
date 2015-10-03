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
import com.capspay.model.setup.BenefitGroup;

@Repository
public class ClientBenefitGroupDaoImpl implements ClientBenefitGroupDao{
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBenefitGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * Get Clients benefit group list 
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ClientBenefitGroup> getClientBenefitGroupList(final Long clientId) {
		logger.info("ClientBenefitGroupDaoIpml -> getClientsComboList");
		List<ClientBenefitGroup> clientBenefitGroupList = new ArrayList<ClientBenefitGroup>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ClientBenefitGroup.GET_CLIENT_BENEFIT_GROUP_LIST);
			resultQuery.setParameter("clientId", clientId);
			clientBenefitGroupList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBenefitGroupList;
		
	}
	
	/**
	 * Save or update client benefit group
	 */
	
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
	
	/**
	 * Get benefit group information based upon benefitGroupId
	 */
	
	@Override
	public BenefitGroup getBenefitGroupById(final Long getBenefitGroupById){
		logger.info("ClientBenefitGroupDaoImpl -> getBenefitGroupById");
		BenefitGroup benefitGroup = new BenefitGroup();
		try {
			 benefitGroup = (BenefitGroup)entityManager.find(BenefitGroup.class, getBenefitGroupById);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return benefitGroup;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	

}
