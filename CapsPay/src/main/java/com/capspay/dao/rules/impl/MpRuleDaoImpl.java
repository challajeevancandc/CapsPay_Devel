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

import com.capspay.dao.rules.MpRuleDao;
import com.capspay.dto.rules.MpRuleDto;
import com.capspay.dto.rules.MpRuleHeaderDetailDto;
import com.capspay.dto.rules.MpRuleHeaderDto;
import com.capspay.model.rules.MpRule;
import com.capspay.model.rules.MpRuleHeader;
import com.capspay.model.rules.MpRuleHeaderDetail;

/**
 * DB layer for hg_meal_penalty(MpRules) table
 * 
 * @author svangara
 * 
 */
@Repository
@SuppressWarnings("unchecked")
public class MpRuleDaoImpl implements MpRuleDao {
	
	private static final Logger logger = LoggerFactory.getLogger(MpRuleDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * Get Mp Rules list for combo
	 */

	@Override
	public List<MpRule> getMpRulesComboList() {
		List<MpRule> mpRulesComboList = new ArrayList<MpRule>();
		logger.info("MpRuleDaoImpl -> getMpRulesComboList");
		try {
			mpRulesComboList = (List<MpRule>) entityManager.createNamedQuery(MpRule.GET_MP_RULES_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return mpRulesComboList;
	}
	
	@Override
	public List<MpRuleDto> getMpRulesList() {
		logger.info("MpRuleDaoImpl -> getMpRulesList");
		return sessionTemplate.selectList("mpRuleHeaderDetailSqlMap.getMpRulesList");
	}
	
	
	@Override
	public List<Object> getMpRulesEffectiveDates(final Integer mpRuleId) {
		logger.info("MpRuleDaoImpl -> getMpRulesEffectiveDateList");
		List<Object> resultList = new ArrayList<Object>();
		try {
			Query resultQuery = entityManager.createNativeQuery("SELECT effective_date FROM capspay.hg_meal_penalty_detail WHERE is_deleted = 0 AND meal_penalty_id = :mpRuleId ORDER BY effective_date DESC ");
			resultQuery.setParameter("mpRuleId", mpRuleId);
			resultList = (List<Object>) resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return resultList;
	}

	
	@Override
	public List<MpRuleHeaderDetailDto> getMpHeaderDetails(Integer mpRuleMealId) {
		logger.info("MpRuleDaoImpl -> getMpHeaderDetails");
		return sessionTemplate.selectList("mpRuleHeaderDetailSqlMap.getMpRuleHeaderDetailListById", mpRuleMealId);
	}

	@Override
	public MpRuleHeaderDto getMpHeader(Integer mpRuleId, String effectiveDate) {
		logger.info("MpRuleDaoImpl -> getMpHeader");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("mpRuleId", mpRuleId);
		params.put("effectiveDate", effectiveDate);
		MpRuleHeaderDto MpRuleHeaderDto = new MpRuleHeaderDto();
		MpRuleHeaderDto = sessionTemplate.selectOne("mpRuleHeaderDetailSqlMap.getMpRuleHeader", params);
		return MpRuleHeaderDto;
	}

	@Override
	public MpRule saveOrUpdateMpRule(MpRule mpRule) {
		logger.info("MpRuleDaoImpl -> saveOrUpdateMpRule");
		return entityManager.merge(mpRule);
	}

	@Override
	public MpRuleHeader saveOrUpdateMpRuleHeader(MpRuleHeader mpRuleHeader) {
		logger.info("MpRuleDaoImpl -> saveOrUpdateMpRuleHeader");
		return entityManager.merge(mpRuleHeader);
	}

	@Override
	public MpRuleHeaderDetail saveOrUpdateMpRuleHeaderDetail(MpRuleHeaderDetail mpRuleHeaderDetail) {
		logger.info("MpRuleDaoImpl -> saveOrUpdateMpRuleHeaderDetail");
		return entityManager.merge(mpRuleHeaderDetail);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
