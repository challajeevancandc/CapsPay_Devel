package com.capspay.dao.system.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.OtherPayDefinitionDao;
import com.capspay.dto.system.OtherPayDefinitionComboDto;
import com.capspay.dto.system.OtherPayDefinitionDto;
import com.capspay.model.system.OtherPayDefinition;
import com.capspay.model.system.OtherPayScaleRate;

@Repository
public class OtherPayDefinitionDaoImpl implements OtherPayDefinitionDao {

	private static final Logger logger = LoggerFactory.getLogger(OtherPayDefinitionDaoImpl.class);
	
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * To Get OtherPayDefinition List
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<OtherPayDefinition> getOtherPayDefinitionList() {
		logger.info("OtherPayDefinitionDaoImpl -> getOtherPayDefinitionList");
		return entityManager.createNamedQuery(OtherPayDefinition.GET_OTHER_PAY_DEFINITION_LIST).getResultList();
	}

	/**
	 * saving or update OtherPayDefinition data to database .
	 */
	@Override
	public OtherPayDefinition saveOrUpdateOtherPayDefinition(OtherPayDefinition otherPayDefinition) {
		logger.info("OtherPayDefinitionDaoImpl -> saveOrUpdateOtherPayDefinition");
		otherPayDefinition = entityManager.merge(otherPayDefinition);
		return otherPayDefinition;
	}
	
	/**
	 * saving or update OtherPayScaleRate data to database .
	 */
	@Override
	public OtherPayScaleRate saveOrUpdateOtherPayScaleRate(OtherPayScaleRate otherPayScaleRate) {
		logger.info("OtherPayDefinitionDaoImpl -> saveOrUpdateOtherPayDefinition");
		otherPayScaleRate = entityManager.merge(otherPayScaleRate);
		return otherPayScaleRate;
	}
	
	/**
	 * To Get OtherPayDefinition Combo List
	 */
	@Override
	public List<OtherPayDefinitionComboDto> getOtherPayDefinitionComboList() {
		logger.info("OtherPayDefinitionDaoImpl -> getOtherPayDefinitionComboList");
		return sessionTemplate.selectList("otherPayDefinitionComboSqlMap.getOtherPayComboList");
	}
	
	/**
	 * To Get OtherPayDefinition Record By Id
	 */
	@Override
	public OtherPayDefinitionDto getOtherPayDefinitionListById(Long otherPayDefinitionId) {
		logger.info("OtherPayDefinitionDaoImpl -> getOtherPayDefinitionListById");
		OtherPayDefinitionDto otherPayDefinitionDto = new OtherPayDefinitionDto();
		Query query = entityManager.createNamedQuery(OtherPayDefinition.GET_OTHER_PAY_DEFINITION_LIST_BY_ID);
		query.setParameter("otherPayDefinitionId", otherPayDefinitionId);
		otherPayDefinitionDto = (OtherPayDefinitionDto) query.getSingleResult();
		return otherPayDefinitionDto;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	

}
