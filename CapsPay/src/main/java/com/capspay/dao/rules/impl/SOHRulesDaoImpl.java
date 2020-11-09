package com.capspay.dao.rules.impl;

import java.util.ArrayList;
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

import com.capspay.dao.rules.SOHRulesDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.SOHRulesHeaderDto;
import com.capspay.dto.rules.SOHRulesDto;
import com.capspay.model.rules.SOHRule;
import com.capspay.model.rules.SOHRulesHeader;
import com.capspay.utils.ApplicationConstants;

/**
 * DB layer for Hg_Spread_Of_Hours_Rule(SOHRule) table
 * 
 * @author svangara
 * 
 */
@Repository
public class SOHRulesDaoImpl implements SOHRulesDao {
	
	private static final Logger logger = LoggerFactory.getLogger(SOHRulesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	
	/**
	 * Get Spread Of Hours Rules list for grid 
	 */
	@Override
	public List<SOHRulesDto> getSOHRuleList() {
		logger.info("SOHRulesDaoImpl -> getSOHRuleList");
		return sessionTemplate.selectList("sohRuleSqlMap.getSOHRuleList");
	}
	
	/**
	 * Get Spread Of Hours Rule details list
	 */
	@Override
	public List<SOHRulesHeaderDto> getSOHRuleHeaderList(Integer sohRuleId, String effectiveDate) {
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("sohRuleId", sohRuleId);
		param.put("effectiveDate", effectiveDate);
		List<SOHRulesHeaderDto> sohRulesHeaderDto = new ArrayList<SOHRulesHeaderDto>();
		sohRulesHeaderDto = sessionTemplate.selectList("sohRuleSqlMap.getSOHRuleHeaderList", param);
		return sohRulesHeaderDto;
		
	}

	/**
	 * Get EffectiveDate List
	 */
	@Override
	public List<RulesEffectiveDateComboDto> getSOHRuleEfectiveDateList(Integer sohRuleId) {
		logger.info("SOHRulesDaoImpl -> getSOHRuleEfectiveDateList");
		return sessionTemplate.selectList("sohRuleSqlMap.getSOHRuleEfectiveDateList", sohRuleId);
	}

	/**
	 * To Save SOH rule 
	 */
	@Override
	public SOHRule saveOrUpdateSOHRules(SOHRule sohRule) {
		logger.info("SOHRulesDaoImpl -> saveOrUpdateSOHRules");
		return entityManager.merge(sohRule);
	}

	/**
	 * To Save SOH rule Header
	 */
	@Override
	public SOHRulesHeader saveOrUpdateSOHRulesHeader(SOHRulesHeader sohRulesHeader) {
		logger.info("SOHRulesDaoImpl -> saveOrUpdateSOHRulesHeader");
		return entityManager.merge(sohRulesHeader);
	}
	
	@Override
	public void deleteSOHRulesHeader(Integer sohRuleId, Integer updateUser) {
		logger.info("SOHRulesDaoImpl -> deleteSOHRulesHeader");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("sohRuleId", sohRuleId);
		param.put("updateUser", updateUser);
		sessionTemplate.update("sohRuleSqlMap.deleteSOHRulesHeader", sohRuleId);
	}
	
	@Override
	public List<SOHRulesDto> getSOHRulesComboList() {
		return sessionTemplate.selectList("sohRuleSqlMap.getSOHRulesComboList");
	}
	

	@Override
	public String checkSOHInUse(Integer sohRuleId) {
		logger.info("SOHRulesDaoImpl -> checkSOHInUse");
		String sohUsed = sessionTemplate.selectOne("sohRuleSqlMap.checkSOHInUse", sohRuleId);
		if (sohUsed == null) {
			sohUsed = ApplicationConstants.EMPTY_STRING;
		}
		return sohUsed;
	}
	
	@Override
	public String checkDuplicateSOH(Integer sohRuleId, Long locationId) {
		logger.info("SOHRulesDaoImpl -> checkSOHInUse");
		Map<String, Object> param = new HashMap<>();
		if(sohRuleId == null) {
			sohRuleId = 0;
		}
		param.put("sohRuleId", sohRuleId);
		param.put("locationId", locationId);
		String sohUsed = sessionTemplate.selectOne("sohRuleSqlMap.checkDuplicateSOH", param);
		if (sohUsed == null) {
			sohUsed = ApplicationConstants.EMPTY_STRING;
		}
		return sohUsed;
	}
	
	@Override
	public String checkLocationExistInStateMinWage(String locationCode) {
		logger.info("SOHRulesDaoImpl -> checkLocationExistInStateMinWage");
		return sessionTemplate.selectOne("sohRuleSqlMap.checkLocationCodeInStateMinWage", locationCode);
	}
	
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}