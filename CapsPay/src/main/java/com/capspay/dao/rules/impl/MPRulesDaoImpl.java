package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.MPRulesDao;
import com.capspay.model.rules.MPRules;

/**
 * DB layer for hg_meal_penalty(MPRules) table
 * 
 * @author svangara
 * 
 */
@Repository
@SuppressWarnings("unchecked")
public class MPRulesDaoImpl implements MPRulesDao {
	private static final Logger logger = LoggerFactory.getLogger(MPRulesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get MP Rules list for combo
	 */

	@Override
	public List<MPRules> getMPRulesComboList() {
		List<MPRules> mpRulesComboList = new ArrayList<MPRules>();
		logger.info("MPRulesDaoImpl -> getMPRulesComboList");
		try {
			return (List<MPRules>) entityManager.createNamedQuery(MPRules.GET_MP_RULES_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return mpRulesComboList;
	}
	
	@Override
	public List<MPRules> getMPRulesList() {
		List<MPRules> mpRulesList = new ArrayList<MPRules>();
		logger.info("MPRulesDaoImpl -> getMPRulesList");
		try {
			mpRulesList = (List<MPRules>) entityManager.createNamedQuery(MPRules.GET_MP_RULES_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return  mpRulesList;
	}
	
	
	@Override
	public List<Object> getMPRulesEffectiveDateList(final Long mpRuleId) {
		logger.info("MPRulesDaoImpl -> getMPRulesEffectiveDateList");
		List<Object> resultList = new ArrayList<Object>();
		try {
			Query resultQuery = entityManager.createNativeQuery("SELECT effective_date FROM hg_meal_penalty_detail WHERE deleted = 0 AND idMeal_penalty = :mpRuleId ORDER BY effective_date DESC ");
			resultQuery.setParameter("mpRuleId", mpRuleId);
			resultList = (List<Object>) resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return resultList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
