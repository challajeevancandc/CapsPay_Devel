package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.ChangeOfDayDao;
import com.capspay.model.rules.ChangeOfDay;

/**
 * DB layer for hg_change_of_day_rule(ChangeOfDay) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ChangeOfDayDaoImpl implements ChangeOfDayDao {
	private static final Logger logger = LoggerFactory
			.getLogger(ChangeOfDayDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get ChangeOfDay list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<ChangeOfDay> getChangeOfDayComboList() {
		List<ChangeOfDay> changeOfDayComboList = new ArrayList<ChangeOfDay>();
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayComboList");
		try {
			return (List<ChangeOfDay>) entityManager.createNamedQuery(ChangeOfDay.GET_CHANGE_OF_DAY_COMBO_LIST_BY_RULES).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return changeOfDayComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@SuppressWarnings("unchecked")
	@Override
	public List<ChangeOfDay> getChangeOfDayList() {
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayList");
		List<ChangeOfDay> ChangeOfDayList = new ArrayList<ChangeOfDay>();
		
		try {
			Query query = entityManager.createNamedQuery(ChangeOfDay.GET_CHANGE_OF_DAY_LIST);
			ChangeOfDayList = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return ChangeOfDayList;
	}

	@Override
	public ChangeOfDay saveOrUpdateChangeOfDay(ChangeOfDay changeOfDay) {
		logger.info("ChangeOfDayDaoImpl -> saveOrUpdateChangeOfDay");
		changeOfDay = entityManager.merge(changeOfDay);
		return changeOfDay;
	}
}
