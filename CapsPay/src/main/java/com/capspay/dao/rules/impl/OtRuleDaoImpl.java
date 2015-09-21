package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.OtRuleDao;
import com.capspay.model.rules.OtRule;

/**
 * DB layer for hg_rule(OTRules) table
 * 
 * @author bpatil
 * 
 */
@Repository
@SuppressWarnings("unchecked")
public class OtRuleDaoImpl implements OtRuleDao {
	private static final Logger logger = LoggerFactory.getLogger(OtRuleDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	public List<OtRule> getOTRuleList() {
		List<OtRule> otRulesComboList = new ArrayList<OtRule>();
		logger.info("OTRulesDaoImpl -> getOTRulesComboList");
		try {
			otRulesComboList = (List<OtRule>) entityManager.createNamedQuery(OtRule.GET_OT_RULE_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return  otRulesComboList;
	}
	
	
	@Override
	public List<Object> getOtRuleEffectiveDateList(final Long otRuleId) {
		logger.info("OTRulesDaoImpl -> getOTRulesComboList");
		List<Object> resultList = new ArrayList<Object>();
		try {
			Query resultQuery = entityManager.createNativeQuery("SELECT effective_date FROM hg_rule_header WHERE deleted = 0 AND idhg_rule = :otRuleId ORDER BY effective_date DESC ");
			resultQuery.setParameter("otRuleId", otRuleId);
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
