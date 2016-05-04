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

	@Autowired
	SqlSessionTemplate sessionTemplate;

	@Override
	public List<OtRule> getOTRuleList() {
		logger.info("OTRulesDaoImpl -> getOTRulesComboList");
		return (List<OtRule>) entityManager.createNamedQuery(OtRule.GET_OT_RULE_LIST).getResultList();
	}

	@Override
	public List<Object> getOtRuleEffectiveDateList(final Integer otRuleId) {
		logger.info("OTRulesDaoImpl -> getOTRulesComboList");
		Query resultQuery = entityManager.createNativeQuery("SELECT effective_date FROM capspay.hg_ot_rule_header WHERE is_deleted = 0 AND ot_rule_id = :otRuleId ORDER BY effective_date DESC ");
		resultQuery.setParameter("otRuleId", otRuleId);
		return (List<Object>) resultQuery.getResultList();
	}

	@Override
	public OtRuleHeaderDto getOtHeader(Integer otRuleId, String effectiveDate) {
		logger.info("OTRulesDaoImpl -> getOtHeader");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("otRuleId", otRuleId);
		params.put("effectiveDate", effectiveDate);
		return sessionTemplate.selectOne("otRuleHeaderDetailSqlMap.getOtRuleHeader", params);
	}

	@Override
	public List<OtRuleHeaderDetailDto> getOtHeaderDetails(final Integer otRuleHeaderId) {
		logger.info("OTRulesDaoImpl -> getOtHeaderDetailsList");
		return sessionTemplate.selectList("otRuleHeaderDetailSqlMap.getOtRuleHeaderDetails", otRuleHeaderId);
	}
	
	@Override
	public List<OtRuleMultiplierDetailDto> getOtDetailMultipliers(final Integer otRuleDetailId) {
		logger.info("OTRulesDaoImpl -> getOtDetailMultipliers");
		return sessionTemplate.selectList("otRuleHeaderDetailSqlMap.getOtDetailMultipliers", otRuleDetailId);
	}

	@Override
	public OtRule saveOrUpdateOtRule(OtRule otRule) {
		logger.info("OTRulesDaoImpl -> saveOrUpdateOtRule");
		return entityManager.merge(otRule);
	}
	
	@Override
	public OtRuleHeader saveOrUpdateOtRuleHeader(OtRuleHeader otRuleHeader) {
		logger.info("OTRulesDaoImpl -> saveOrUpdateOtRuleHeader");
		return entityManager.merge(otRuleHeader);
	}
	
	@Override
	public OtRuleHeaderDetail saveOrUpdateOtRuleHeaderDetail(OtRuleHeaderDetail otRuleHeaderDetail) {
		logger.info("OTRulesDaoImpl -> saveOrUpdateOtRuleHeaderDetail");
		return entityManager.merge(otRuleHeaderDetail);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
