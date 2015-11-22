package com.capspay.dao.system.impl;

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

import com.capspay.dao.system.HolidayDefinitionDao;
import com.capspay.dto.system.HolidayDefinitionDto;
import com.capspay.model.system.HolidayDefinition;

/**
 * DB layer for the su_holiday_def
 * 
 * @author svangara
 * 
 */
@Repository
public class HolidayDefinitionDaoImpl implements HolidayDefinitionDao {

	private static final Logger logger = LoggerFactory.getLogger(HolidayDefinitionDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<HolidayDefinitionDto> getAllHolidayDetails() {
		logger.info("HolidayDefinitionDaoImpl -> getAllHolidayDetails");
		List<HolidayDefinitionDto> holidayDefinitionList = new ArrayList<HolidayDefinitionDto>();
		holidayDefinitionList = sessionTemplate.selectList("holidayDefinitionSqlMap.getHolidayDefinitionList");
		return holidayDefinitionList;
	}

	@Override
	public HolidayDefinition saveOrUpdateHolidayDefinition(HolidayDefinition holidayDefinition) {
		logger.info("HolidayDefinitionDaoImpl -> saveOrUpdateHolidayDefinition");
		holidayDefinition = entityManager.merge(holidayDefinition);
		return holidayDefinition;
	}

	@Override
	@SuppressWarnings("unchecked")
	public List<HolidayDefinition> getHolidayDefinitionComboList(String filterParam) {
		logger.info("HolidayDefinitionDaoImpl -> getHolidayDefinitionComboList");
		List<HolidayDefinition> holidayDefinitionComboList = new ArrayList<HolidayDefinition>();
		Query resultQuery = null;
		resultQuery = entityManager.createNamedQuery(HolidayDefinition.GET_HOLIDAY_DEFINITION_COMBO_LIST);
		holidayDefinitionComboList = resultQuery.getResultList();
		return holidayDefinitionComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
