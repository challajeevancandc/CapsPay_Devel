package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.SickTimeAccrualRulesDao;
import com.capspay.dto.rules.SickTimeAccrualRulesDto;
import com.capspay.model.rules.SickTimeAccrualRules;

/**
 * DB layer for sick_time_accrual_rule(SickTimeAccrualRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class SickTimeAccrualRulesDaoImpl implements SickTimeAccrualRulesDao {
	private static final Logger logger = LoggerFactory.getLogger(SickTimeAccrualRulesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Sick Time Accrual Rules list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<SickTimeAccrualRules> getSickTimeAccrualRulesList() {
		logger.info("SickTimeAccrualRulesDaoImpl -> getSickTimeAccrualRulesList");
		List<SickTimeAccrualRules> sickTimeAccrualRulesList = new ArrayList<SickTimeAccrualRules>();
		try {
			Query resultQuery = entityManager.createNamedQuery(SickTimeAccrualRules.GET_SICK_TIME_ACCRUAL_RULES_LIST);
			sickTimeAccrualRulesList =  resultQuery.getResultList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return sickTimeAccrualRulesList;
	}

	/**
	 * saving or update Sick Time Accrual Rules data to database .
	 */
	@Override
	public SickTimeAccrualRules saveOrUpdateSickTimeAccrualRules(SickTimeAccrualRules sickTimeAccrualRules) {
		logger.info("SickTimeAccrualRulesDaoImpl -> saveOrUpdateSickTimeAccrualRules");
		try {
			sickTimeAccrualRules = entityManager.merge(sickTimeAccrualRules);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return sickTimeAccrualRules;
	}
	
	@Override
	public List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesComboList() {
		logger.info("SickTimeAccrualRulesDaoImpl -> getSickTimeAccrualRulesComboList");
		return sessionTemplate.selectList("clientSickTimeAccrualRuleSqlMap.getSickTimeAccrualRulesComboList");
	}

	@Override
	public Integer isRuleInUse(Integer sickTimeAccrualRuleId) {
		logger.info("SickTimeAccrualRulesDaoImpl -> isRuleInUse ruleId : "+sickTimeAccrualRuleId);

		return sessionTemplate.selectOne("clientSickTimeAccrualRuleSqlMap.isRuleInUse",sickTimeAccrualRuleId);
	}

	@Override
	public Integer isRuleNameChanged(Integer sickTimeAccrualRuleId,String ruleName) {
		logger.info("SickTimeAccrualRulesDaoImpl -> isRuleNameChanged ruleId : "+sickTimeAccrualRuleId + " ruleName : "+ruleName);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("sickTimeAccrualRuleId", sickTimeAccrualRuleId);
		params.put("ruleName", ruleName);
		return sessionTemplate.selectOne("clientSickTimeAccrualRuleSqlMap.isRuleNameChanged",params);

	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
