package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dto.rules.FringeLineDetailWelfareDaysDto;
import com.capspay.model.rules.FringeLineDetailWelfareDays;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.FringeRuleLineDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;
import com.capspay.model.rules.FringeRuleLine;
import com.capspay.model.rules.FringeRuleLineDetail;

@Repository
public class FringeRuleLineDaoImpl implements FringeRuleLineDao {

	private static final Logger logger = LoggerFactory.getLogger(FringeRuleLineDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<FringeRuleLineDto> getFringeRuleLineList(Integer fringeRuleId) {
		logger.info("FringeRuleLineDaoImpl -> getFringeRuleLineList "+fringeRuleId);
		return sessionTemplate.selectList("fringeRuleLineSqlMap.getFringeRuleLineList", fringeRuleId);
	}

	@Override
	public FringeRuleLineDetailDto getFringeRuleLineDetails(Integer fringeLineId, Date effectiveDate) {
		logger.info("FringeRuleLineDaoImpl -> getFringeRuleLineDetails "+fringeLineId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fringeLineId", fringeLineId);
		params.put("effectiveDate", effectiveDate);
		return sessionTemplate.selectOne("fringeRuleLineSqlMap.getFringeRuleLineDetails", params);
	}

	@Override
	public FringeRuleLine saveOrUpdateFringeRuleLine(FringeRuleLine fringeRuleLine) {
		logger.info("FringeRuleLineDaoImpl -> saveOrUpdateFringeRuleLine "+" fringeRuleId "+fringeRuleLine.getFringeRuleId()+" "+fringeRuleLine.getFringeLineId());
		return entityManager.merge(fringeRuleLine);
	}

	@Override
	public FringeRuleLineDetail saveOrUpdateFringeRuleLineDetail(FringeRuleLineDetail fringeRuleLineDetail) {
		logger.info("FringeRuleLineDaoImpl -> saveOrUpdateFringeRuleLineDetail "+fringeRuleLineDetail.getFringeLineDetailId()+" "+fringeRuleLineDetail.getFringeLineId());
		fringeRuleLineDetail =  entityManager.merge(fringeRuleLineDetail);
		entityManager.flush();
		return fringeRuleLineDetail;

	}

	@Override
	public List<RulesEffectiveDateComboDto> getFringeLineEffectiveDateList(Integer fringeLineId) {
		logger.info("FringeRuleLineDaoImpl -> getFringeLineEffectiveDateList "+fringeLineId);
		return sessionTemplate.selectList("fringeRuleLineSqlMap.getFringeLineEffectiveDateList", fringeLineId);
	}
	
	@Override
	public List<FringeRuleLineDetailDto> getFringeRuleLineDetailList(Integer fringeLineId) {
		logger.info("FringeRuleLineDaoImpl -> getFringeRuleLineDetailList "+fringeLineId);
		return sessionTemplate.selectList("fringeRuleLineSqlMap.getFringeRuleLineDetailList", fringeLineId);
	}
	
	@Override
	public List<FringeRuleLineDto> getFringeRuleLines(Integer fringeRuleId) {
		logger.info("FringeRuleLineDaoImpl -> getFringeRuleLines "+fringeRuleId);
		return sessionTemplate.selectList("fringeRuleLineSqlMap.getFringeRuleLines", fringeRuleId);
	}

	@Override
	public List<FringeLineDetailWelfareDaysDto> getFringeLineDetailWelfareDays(Integer fringeLineDetailId) throws Exception {
		return sessionTemplate.selectList("fringeRuleLineSqlMap.getFringeLineDetailWelfareDays", fringeLineDetailId);
	}

	@Override
	public void saveOrUpdateFringeRuleLineWelfareDays(FringeLineDetailWelfareDays fringeLineDetailWelfareDays) {
		logger.info("FringeRuleLineDaoImpl -> saveOrUpdateFringeRuleLine "+fringeLineDetailWelfareDays.getFringeLineDetailWelfareDayId());
		entityManager.merge(fringeLineDetailWelfareDays);
		entityManager.flush();
	}


	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
