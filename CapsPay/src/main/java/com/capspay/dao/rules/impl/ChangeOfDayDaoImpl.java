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

import com.capspay.dao.rules.ChangeOfDayDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ChangeOfDayDto;
import com.capspay.dto.rules.ChangeOfDayRuleDetailDto;
import com.capspay.model.rules.ChangeOfDay;
import com.capspay.model.rules.ChangeOfDayRuleDetail;

/**
 * DB layer for hg_change_of_day_rule(ChangeOfDay) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ChangeOfDayDaoImpl implements ChangeOfDayDao {

	private static final Logger logger = LoggerFactory.getLogger(ChangeOfDayDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;

	/**
	 * Get ChangeOfDay list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<ChangeOfDay> getChangeOfDayComboList() {
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayComboList");
		List<ChangeOfDay> changeOfDayComboList = new ArrayList<ChangeOfDay>();
		try {
			changeOfDayComboList = (List<ChangeOfDay>) entityManager.createNamedQuery(ChangeOfDay.GET_CHANGE_OF_DAY_COMBO_LIST_BY_RULES).getResultList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return changeOfDayComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public List<ChangeOfDayDto> getChangeOfDayList() {
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayList");
		return sessionTemplate.selectList("changeOfDaySqlMap.getChangeOfDayList");
	}

	@Override
	public List<RulesEffectiveDateComboDto> getChangeOfDayEffectiveDateList(Integer changeOfDayRuleId) {
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayEffectiveDateList");
		return sessionTemplate.selectList("changeOfDayRuleDetailSqlMap.getChangeOfDayEffectiveDateList", changeOfDayRuleId);
	}

	public List<ChangeOfDayRuleDetailDto> getChangeOfDayRulesDetails(Integer changeOfDayRuleId, String effectiveDate) {
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayRulesDetails");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("changeOfDayRuleId", changeOfDayRuleId);
		params.put("effectiveDate", effectiveDate);
		return sessionTemplate.selectList("changeOfDayRuleDetailSqlMap.getChangeOfDayRuleDeatilList", params);
	}

	@Override
	public ChangeOfDay saveOrUpdateChangeOfDay(ChangeOfDay changeOfDay) {
		logger.info("ChangeOfDayDaoImpl -> saveOrUpdateChangeOfDay");
		changeOfDay = entityManager.merge(changeOfDay);
		return changeOfDay;
	}

	@Override
	public ChangeOfDayRuleDetail saveOrUpdateChangeOfDayRuleDetail(ChangeOfDayRuleDetail changeOfDayRuleDetail) {
		logger.info("ChangeOfDayDaoImpl -> saveOrUpdateChangeOfDayRuleDetail");
		changeOfDayRuleDetail = entityManager.merge(changeOfDayRuleDetail);
		return changeOfDayRuleDetail;
	}
}
