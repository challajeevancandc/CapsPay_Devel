package com.capspay.dao.client.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientBenefitGroupDao;
import com.capspay.dto.client.ClientBenefitGroupDto;
import com.capspay.model.client.ClientBenefitGroup;
import com.capspay.model.setup.BenefitGroup;

@Repository
public class ClientBenefitGroupDaoImpl implements ClientBenefitGroupDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBenefitGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Clients benefit group list 
	 */
	
	@Override
	public List<ClientBenefitGroupDto> getClientBenefitGroupList(Long clientId) {
		return sessionTemplate.selectList("clientBenefitGroupSqlMap.getClientBenefitGroupList", clientId);
	}
	/*@SuppressWarnings("unchecked")
	@Override
	public List<ClientBenefitGroup> getClientBenefitGroupList(final Long clientId) {
		logger.info("ClientBenefitGroupDaoIpml -> getClientBenefitGroupList");
		List<ClientBenefitGroup> clientBenefitGroupList = new ArrayList<ClientBenefitGroup>();
		Query resultQuery = entityManager.createNamedQuery(ClientBenefitGroup.GET_CLIENT_BENEFIT_GROUP_LIST);
		resultQuery.setParameter("clientId", clientId);
		clientBenefitGroupList =  resultQuery.getResultList();
		return clientBenefitGroupList;
	}*/
	
	/**
	 * Save or update client benefit group
	 */
	
	@Override
	public ClientBenefitGroup saveOrUpdateClientBenefitGroup(ClientBenefitGroup clientBenefitGroup) {
		logger.info("ClientBenefitGroupDaoImpl -> saveOrUpdateClientBenefitGroup");
		clientBenefitGroup = entityManager.merge(clientBenefitGroup);
		return clientBenefitGroup;
	}
	
	/**
	 * Get benefit group information based upon benefitGroupId
	 */
	
	@Override
	public BenefitGroup getBenefitGroupById(final Long benefitGroupId) {
		logger.info("ClientBenefitGroupDaoImpl -> getBenefitGroupById");
		BenefitGroup benefitGroup = new BenefitGroup();
		benefitGroup = (BenefitGroup)entityManager.find(BenefitGroup.class, benefitGroupId);
		return benefitGroup;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	

	

}
