package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.Date;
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
import com.capspay.dto.rules.MpRuleHeaderDto;
import com.capspay.dto.rules.MpRuleHeaderDetailDto;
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
			return (List<MpRule>) entityManager.createNamedQuery(MpRule.GET_MP_RULES_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return mpRulesComboList;
	}
	
	@Override
	public List<MpRule> getMpRulesList() {
		List<MpRule> mpRulesList = new ArrayList<MpRule>();
		logger.info("MpRuleDaoImpl -> getMpRulesList");
		try {
			mpRulesList = (List<MpRule>) entityManager.createNamedQuery(MpRule.GET_MP_RULES_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return  mpRulesList;
	}
	
	
	@Override
	public List<Object> getMpRulesEffectiveDates(final Long mpRuleId) {
		logger.info("MpRuleDaoImpl -> getMpRulesEffectiveDateList");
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

	
	@Override
	public List<MpRuleHeaderDetailDto> getMpHeaderDetails(Long mpRuleMealId) {
		logger.info("MpRuleDaoImpl -> getMpHeaderDetails");
		return sessionTemplate.selectList("mpRuleHeaderDetailSqlMap.getMpRuleHeaderDetailListById", mpRuleMealId);
	}

	@Override
	public MpRuleHeaderDto getMpHeader(Long mpRuleId, Date effectiveDate) {
		logger.info("MpRuleDaoImpl -> getMpHeader");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("mpRuleId", mpRuleId);
		params.put("effectiveDate", effectiveDate);
		System.out.println("mpRuleId : "+mpRuleId);
		System.out.println("effectiveDate: "+effectiveDate);
		MpRuleHeaderDto MpRuleHeaderDto = new MpRuleHeaderDto();
		MpRuleHeaderDto = sessionTemplate.selectOne("mpRuleHeaderDetailSqlMap.getMpRuleHeader", params);
		System.out.println(MpRuleHeaderDto);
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
