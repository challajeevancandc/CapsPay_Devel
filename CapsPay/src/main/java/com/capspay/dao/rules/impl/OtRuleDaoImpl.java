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

import com.capspay.dao.rules.OtRuleDao;
import com.capspay.dto.rules.OtRuleHeaderDetailDto;
import com.capspay.dto.rules.OtRuleHeaderDto;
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
	
	@Autowired
	SqlSessionTemplate sessionTemplate; 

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
	
	@Override
	public OtRuleHeaderDto getOtHeader(Long otRuleId, Date effectiveDate) {
		logger.info("OTRulesDaoImpl -> getOtHeader");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("otRuleId", otRuleId);
		params.put("effectiveDate", effectiveDate);
		return sessionTemplate.selectOne("otRuleHeaderDetailSqlMap.getOtRuleHeader", params);
	}
	
	@Override
	public List<OtRuleHeaderDetailDto> getOtHeaderDetails(final Long otRuleHeaderId) {
		logger.info("OTRulesDaoImpl -> getOtHeaderDetailsList");
		return sessionTemplate.selectList("otRuleHeaderDetailSqlMap.getOtRuleHeaderDetails", otRuleHeaderId);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
