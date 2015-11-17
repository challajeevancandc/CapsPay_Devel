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

import com.capspay.dao.rules.ChangeOfDayDao;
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
		List<ChangeOfDay> changeOfDayComboList = new ArrayList<ChangeOfDay>();
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayComboList");
		try {
			return (List<ChangeOfDay>) entityManager.createNamedQuery(ChangeOfDay.GET_CHANGE_OF_DAY_COMBO_LIST_BY_RULES).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return changeOfDayComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@SuppressWarnings("unchecked")
	@Override
	public List<ChangeOfDay> getChangeOfDayList() {
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayList");
		List<ChangeOfDay> ChangeOfDayList = new ArrayList<ChangeOfDay>();
		
		try {
			Query query = entityManager.createNamedQuery(ChangeOfDay.GET_CHANGE_OF_DAY_LIST);
			ChangeOfDayList = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return ChangeOfDayList;
	}
	
	@SuppressWarnings("unchecked")
	@Override
	public List<Object> getChangeOfDayEffectiveDateList(Long changeOfDayRuleId) {
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayEffectiveDateList");
		Query resultQuery = entityManager.createNativeQuery("SELECT effective_date FROM hg_change_of_day_rule_detail "
															+ "WHERE deleted = 0 AND idhg_change_of_day_rule = :changeOfDayRuleId ORDER BY effective_date DESC ");
		resultQuery.setParameter("changeOfDayRuleId", changeOfDayRuleId);
		return (List<Object>) resultQuery.getResultList();
	}

	public List<ChangeOfDayRuleDetailDto> getChangeOfDayRulesDetails(Long changeOfDayRuleId, Date effectiveDate){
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
