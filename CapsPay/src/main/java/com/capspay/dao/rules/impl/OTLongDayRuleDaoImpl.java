package com.capspay.dao.rules.impl;

import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.OTLongDayRuleDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtLongDayRuleDetailDto;
import com.capspay.dto.rules.OtLongDayRuleDto;
import com.capspay.model.rules.OtLongDayRule;
import com.capspay.model.rules.OtLongDayRuleDetail;

/**
 * DB layer for hg_rule_long_day(OTLongDayRule) table
 * 
 * @author svangara
 * 
 */

@Repository
public class OTLongDayRuleDaoImpl implements OTLongDayRuleDao {
	
	private static final Logger logger = LoggerFactory.getLogger(OTLongDayRuleDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get OT Integer Day Rule list for combo
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<OtLongDayRule> getOTLongDayRuleComboList() {
		logger.info("OTLongDayRuleDaoImpl -> getOTLongDayRuleComboList");
		return (List<OtLongDayRule>) entityManager.createNamedQuery(OtLongDayRule.GET_OT_LONG_DAY_RULE_COMBO_LIST_BY_RULES).getResultList();
	}
	
	@Override
	public List<OtLongDayRuleDto> getOTLongDayRuleList() {
		logger.info("OTLongDayRuleDaoImpl -> getOTLongDayRuleList");
		return sessionTemplate.selectList("otLongDayRuleSqlMap.getOTLongDayRuleList");
	}

	@Override
	public List<RulesEffectiveDateComboDto> getOtLongDayRuleEfectiveDateList(final Integer otLongDayRuleId) {
		logger.info("OTLongDayRuleDaoImpl -> getOtLongDayRuleEfectiveDateList");
		return sessionTemplate.selectList("otLongDayRuleSqlMap.getOtLongDayRuleEfectiveDateList", otLongDayRuleId);
	}
	
	@Override
	public List<OtLongDayRuleDetailDto> getOTLongDayRuleDetailList(final Date effectiveDate, final Integer otLongDayRuleId) {
		logger.info("OTLongDayRuleDaoImpl -> getOTLongDayRuleDetailList");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("effectiveDate", effectiveDate);
		param.put("otLongDayRuleId", otLongDayRuleId);
		return sessionTemplate.selectList("otLongDayRuleSqlMap.getOTLongDayRuleDetailList", param);
	}
	
	@Override
	public OtLongDayRule saveOrUpdateOtLongDayRule(OtLongDayRule otLongDayRule) {
		return entityManager.merge(otLongDayRule);
	}

	@Override
	public OtLongDayRuleDetail saveOrUpdateOtLongDayRuleDetail(OtLongDayRuleDetail otLongDayRuleDetail) {
		return entityManager.merge(otLongDayRuleDetail);
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
