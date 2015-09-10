package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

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

	private static final Logger logger = LoggerFactory
			.getLogger(HolidayDefinitionDaoImpl.class);
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<HolidayDefinition> getAllHolidayDetails() {
		logger.info("HolidayDefinitionDaoImpl -> getAllHolidayDetails");
		return (List<HolidayDefinition>) entityManager.createNamedQuery(HolidayDefinition.GET_HOLIDAY_LIST_BY_EOR).getResultList();
	}

	/**
	 * saving or update holiday definition data to database .
	 */
	
	@Override
	public HolidayDefinition saveOrUpdateHolidayDefinition(HolidayDefinition holidayDefinition) {
		holidayDefinition = entityManager.merge(holidayDefinition);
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
		List<HolidayDefinition> holidayArray = new ArrayList<HolidayDefinition>();
		logger.info("HolidayDefinitionDaoImpl -> getHolidayDefinitionComboList");
		
		try {
			
			return (List<HolidayDefinition>) entityManager.createNamedQuery(HolidayDefinition.GET_HOLIDAY_COMBO_LIST).getResultList();
			
		} 
		catch (Exception e) {
			e.printStackTrace();
		}
		return holidayArray;
	}

}
