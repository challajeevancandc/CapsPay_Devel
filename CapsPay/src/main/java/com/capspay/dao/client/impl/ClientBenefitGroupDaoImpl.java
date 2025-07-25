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
// test1
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Clients benefit group list 
	 */
	@Override
	public List<ClientBenefitGroupDto> getClientBenefitGroupList(Integer clientId) {
		logger.info("ClientBenefitGroupDaoImpl -> getClientBenefitGroupList");
		return sessionTemplate.selectList("clientBenefitGroupSqlMap.getClientBenefitGroupList", clientId);
	}
	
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
	public BenefitGroup getBenefitGroupById(final Integer benefitGroupId) {
		logger.info("ClientBenefitGroupDaoImpl -> getBenefitGroupById");
		return entityManager.find(BenefitGroup.class, benefitGroupId);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
