package com.capspay.dao.rules.impl;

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

import com.capspay.dao.rules.OtRuleDao;
import com.capspay.dto.rules.OtRuleHeaderDetailDto;
import com.capspay.dto.rules.OtRuleHeaderDto;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.model.rules.OtRule;
import com.capspay.model.rules.OtRuleHeader;
import com.capspay.model.rules.OtRuleHeaderDetail;
import com.capspay.model.rules.OtRuleMultiplier;
import com.capspay.model.rules.OtRuleMultiplierDetail;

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

	@Autowired
	SqlSessionTemplate sessionTemplate;

	@SuppressWarnings("unchecked")
	@Override
	public List<OtRule> getOTRuleList() {
		logger.info("OtRuleDaoImpl -> getOTRulesComboList");
		return (List<OtRule>) entityManager.createNamedQuery(OtRule.GET_OT_RULE_LIST).getResultList();
	}

	@SuppressWarnings("unchecked")
	@Override
	public List<Object> getOtRuleEffectiveDateList(final Integer otRuleId) {
		logger.info("OtRuleDaoImpl -> getOTRulesComboList");
		Query resultQuery = entityManager.createNativeQuery("SELECT effective_date FROM capspay.hg_ot_rule_header WHERE is_deleted = 0 AND ot_rule_id = :otRuleId ORDER BY effective_date DESC ");
		resultQuery.setParameter("otRuleId", otRuleId);
		return (List<Object>) resultQuery.getResultList();
	}

	@Override
	public OtRuleHeaderDto getOtHeader(Integer otRuleId, String effectiveDate) {
		logger.info("OtRuleDaoImpl -> getOtHeader");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("otRuleId", otRuleId);
		params.put("effectiveDate", effectiveDate);
		return sessionTemplate.selectOne("otRuleHeaderDetailSqlMap.getOtRuleHeader", params);
	}

	@Override
	public List<OtRuleHeaderDetailDto> getOtHeaderDetails(final Integer otRuleHeaderId) {
		logger.info("OtRuleDaoImpl -> getOtHeaderDetailsList");
		return sessionTemplate.selectList("otRuleHeaderDetailSqlMap.getOtRuleHeaderDetails", otRuleHeaderId);
	}
	
	@Override
	public List<OtRuleMultiplierDetailDto> getOtDetailMultipliers(final Integer otRuleDetailId) {
		logger.info("OtRuleDaoImpl -> getOtDetailMultipliers");
		return sessionTemplate.selectList("otRuleHeaderDetailSqlMap.getOtDetailMultipliers", otRuleDetailId);
	}

	@Override
	public OtRule saveOrUpdateOtRule(OtRule otRule) {
		logger.info("OtRuleDaoImpl -> saveOrUpdateOtRule");
		return entityManager.merge(otRule);
	}
	
	@Override
	public OtRuleHeader saveOrUpdateOtRuleHeader(OtRuleHeader otRuleHeader) {
		logger.info("OtRuleDaoImpl -> saveOrUpdateOtRuleHeader");
		return entityManager.merge(otRuleHeader);
	}
	
	@Override
	public OtRuleHeaderDetail saveOrUpdateOtRuleHeaderDetail(OtRuleHeaderDetail otRuleHeaderDetail) {
		logger.info("OtRuleDaoImpl -> saveOrUpdateOtRuleHeaderDetail");
		return entityManager.merge(otRuleHeaderDetail);
	}
	
	@Override
	public OtRuleMultiplierDetail saveOrUpdateOtRuleMultiplierDetail(OtRuleMultiplierDetail otRuleMultiplierDetail) {
		logger.info("OtRuleDaoImpl -> saveOrUpdateOtRuleMultiplierDetail");
		return entityManager.merge(otRuleMultiplierDetail);
	}

	@Override
	public Integer getRuleMultiplierIdBySortIndex(Integer ruleSortIndex) {
		logger.info("OtRuleDaoImpl -> getRuleMultiplierIdBySortIndex");
		return sessionTemplate.selectOne("otRuleHeaderDetailSqlMap.getRuleMultiplierIdBySortIndex", ruleSortIndex);
	}
	
	@Override
	public OtRuleMultiplier saveOrUpdateOtRuleMultiplier(OtRuleMultiplier otRuleMultiplier) {
		logger.info("OtRuleDaoImpl -> saveOrUpdateOtRuleMultiplier");
		return entityManager.merge(otRuleMultiplier);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
	
}
