package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.OtherPayDefinitionDao;
import com.capspay.dto.system.OtherPayDefinitionComboDto;
import com.capspay.model.system.OtherPayDefinition;

@Repository
public class OtherPayDefinitionDaoImpl implements OtherPayDefinitionDao {

	private static final Logger logger = LoggerFactory.getLogger(OtherPayDefinitionDaoImpl.class);
	
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	
	@SuppressWarnings("unchecked")
	@Override
	public List<OtherPayDefinition> getOtherPayDefinitionList() {
		List<OtherPayDefinition> otherPayDefinitionList = new ArrayList<OtherPayDefinition>();
		logger.info("OtherPayDefinitionDaoImpl -> getOtherPayDefinitionList");
		try {
			otherPayDefinitionList = entityManager.createNamedQuery(OtherPayDefinition.GET_OTHER_PAY_DEFINITION_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otherPayDefinitionList;
	}

	/**
	 * saving or update OtherPayDefinition data to database .
	 */
	@Override
	public OtherPayDefinition saveOrUpdateOtherPayDefinition(OtherPayDefinition hireLocation) {

		logger.info("OtherPayDefinitionDaoImpl -> saveOrUpdateOtherPayDefinition");
		try {
			hireLocation = entityManager.merge(hireLocation);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return hireLocation;
	}
	
	/**
	 * To Get OtherPayDefinition Combo List
	 * @return
	 */
	@Override
	public List<OtherPayDefinitionComboDto> getOtherPayDefinitionComboList() {
		logger.info("OtherPayDefinitionDaoImpl -> getOtherPayDefinitionComboList");
		List<OtherPayDefinitionComboDto> otherPayDefinitionComboDto = new ArrayList<OtherPayDefinitionComboDto>();
		try {
			otherPayDefinitionComboDto = sessionTemplate.selectList("otherPayDefinitionComboSqlMap.getOtherPayComboList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otherPayDefinitionComboDto;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	

}
