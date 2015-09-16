package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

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
public class OtRuleDaoImpl implements OtRuleDao {
	private static final Logger logger = LoggerFactory.getLogger(OtRuleDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	public List<OtRule> getOTRuleList() {
		List<OtRule> otRulesComboList = new ArrayList<OtRule>();
		logger.info("OTRulesDaoImpl -> getOTRulesComboList");
		try {
			return (List<OtRule>) entityManager.createNamedQuery(OtRule.GET_OT_RULE_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otRulesComboList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
