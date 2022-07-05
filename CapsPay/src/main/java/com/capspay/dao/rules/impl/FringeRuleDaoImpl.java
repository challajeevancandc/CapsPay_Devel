package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.FringeRuleDao;
import com.capspay.model.rules.FringeRule;

/**
 * DB layer for fr_fringe_rule(FringeRule) table
 * 
 * @author svangara
 * 
 */
@Repository
public class FringeRuleDaoImpl implements FringeRuleDao {
	private static final Logger logger = LoggerFactory
			.getLogger(FringeRuleDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Fringe Rule list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<FringeRule> getFringeRuleList() {
		logger.info("FringeRuleDaoImpl -> getFringeRuleList");
		return (List<FringeRule>) entityManager.createNamedQuery(FringeRule.GET_FRINGE_RULE_LIST_BY_RULES).getResultList();
	}

	/**
	 * saving or update FringeRule data to database .
	 */
	@Override
	public FringeRule saveOrUpdateFringeRule(FringeRule fringeRule) {
		
		logger.info("FringeRuleDaoImpl -> saveOrUpdateFringeRule");
		try {
			fringeRule = entityManager.merge(fringeRule);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return fringeRule;

	}

	/**
	 * Get Fringe Rule list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<FringeRule> getFringeRuleComboList() {
		List<FringeRule> fringeRuleComboList = new ArrayList<FringeRule>();
		logger.info("FringeRuleDaoImpl -> getFringeRuleComboList");
		try {
			Query query = entityManager.createNamedQuery(FringeRule.GET_FRINGE_RULE_COMBO_LIST_BY_RULES);
			fringeRuleComboList = query.getResultList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return fringeRuleComboList;
		
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
