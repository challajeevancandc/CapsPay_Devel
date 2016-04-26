package com.capspay.dao.rules.impl;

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

import com.capspay.dao.rules.RestViolationRuleDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.RestViolationRuleDetailDto;
import com.capspay.dto.rules.RestViolationRuleDto;
import com.capspay.model.rules.RestViolationRule;
import com.capspay.model.rules.RestViolationRuleDetail;

@Repository
@SuppressWarnings("unchecked")
public class RestViolationRuleDaoImpl implements RestViolationRuleDao {

	private static final Logger logger = LoggerFactory.getLogger(RestViolationRuleDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;

	@Override
	public List<RestViolationRuleDto> getRestViolationRuleList() {
		logger.info("RestViolationRuleDaoImpl -> getRestViolationRuleList");
		return sessionTemplate.selectList("restViolationRulesqlmap.getRestViolationRuleList");
	}

	@Override
	public List<RulesEffectiveDateComboDto> geRestViolationRuleEffectiveDateList(final Integer restViolationRuleId) {
		logger.info("RestViolationRuleDaoImpl -> geRestViolationRuleEffectiveDateList");
		
		return sessionTemplate.selectList("restViolationRulesqlmap.geRestViolationRuleEffectiveDateList" , restViolationRuleId);
	}

	@Override
	public RestViolationRuleDetailDto getRestViolationRuleDetail(Integer restViolationRuleId,String effectiveDate) {
		logger.info("RestViolationRuleDaoImpl -> getRestViolationRuleDetail");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("restViolationRuleId", restViolationRuleId);
		params.put("effectiveDate", effectiveDate);
		return sessionTemplate.selectOne("restViolationRuleDetailSqlMap.getRestViolationRuleDetails", params);
	}

	@Override
	public RestViolationRule saveOrUpdateRestViolationRule(RestViolationRule restViolationRule) {
		logger.info("RestViolationRuleDaoImpl -> saveOrUpdateRestViolationRule");
		return entityManager.merge(restViolationRule);
	}
	
	
	@Override
	public RestViolationRuleDetail saveOrUpdateRestViolationRuleDetail(RestViolationRuleDetail restViolationRuleDetail) {
		logger.info("RestViolationRuleDaoImpl -> saveOrUpdateRestViolationRuleDetail");
		return entityManager.merge(restViolationRuleDetail);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
	

}
