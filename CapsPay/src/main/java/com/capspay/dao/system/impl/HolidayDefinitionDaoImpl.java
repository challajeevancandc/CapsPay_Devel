package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.HolidayDefinitionDao;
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

	@Override
	@SuppressWarnings("unchecked")
	public List<HolidayDefinition> getAllHolidayDetails() {
		logger.info("HolidayDefinitionDaoImpl -> getAllHolidayDetails");
		List<HolidayDefinition> holidayDefinitionList = new ArrayList<HolidayDefinition>();
		Query resultQuery = null;
		try {
			resultQuery = entityManager.createNamedQuery(HolidayDefinition.GET_HOLIDAY_DEFINITION_LIST);
			holidayDefinitionList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return holidayDefinitionList;
	}

	/**
	 * saving or update holiday definition data to database .
	 */
	
	@Override
	public HolidayDefinition saveOrUpdateHolidayDefinition(HolidayDefinition holidayDefinition) {
		logger.info("HolidayDefinitionDaoImpl -> saveOrUpdateHolidayDefinition");
		try {
			holidayDefinition = entityManager.merge(holidayDefinition);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return holidayDefinition;
	}
	
	/**
	 * to get the all HolidayDefinition combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<HolidayDefinition> getHolidayDefinitionComboList(String filterParam) {
		logger.info("HolidayDefinitionDaoImpl -> getHolidayDefinitionComboList");
		List<HolidayDefinition> holidayDefinitionComboList = new ArrayList<HolidayDefinition>();
		Query resultQuery = null;
		try {
			resultQuery = entityManager.createNamedQuery(HolidayDefinition.GET_HOLIDAY_DEFINITION_COMBO_LIST);
			holidayDefinitionComboList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return holidayDefinitionComboList;
	}

}
