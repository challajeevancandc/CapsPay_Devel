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

import com.capspay.dao.rules.ConsecDayRulesDao;
import com.capspay.dto.rules.ConsecDayRulesDetailDto;
import com.capspay.dto.rules.ConsecDayRulesDto;
import com.capspay.model.rules.ConsecDayRules;
import com.capspay.model.rules.ConsecDayRulesDetail;

/**
 * DB layer for hg_consec_day_rule(ConsecDayRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ConsecDayRulesDaoImpl implements ConsecDayRulesDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayPayBandDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * Get Consec Day Rules list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<ConsecDayRules> getConsecDayRulesComboList() {
		List<ConsecDayRules> consecDayRulesComboList = new ArrayList<ConsecDayRules>();
		logger.info("ConsecDayRulesDaoImpl -> getConsecDayRulesComboList");
		try {
			return (List<ConsecDayRules>) entityManager.createNamedQuery(ConsecDayRules.GET_CONSEC_DAY_RULES_COMBO_LIST_BY_RULES).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return consecDayRulesComboList;
		
		/*logger.info("ConsecDayRulesDaoImpl -> getConsecDayRulesComboList");
		ArrayList<Object[]> consecDayRulesArray = new ArrayList<Object[]>();
		try {
			List<Object[]> consecDayRulesList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(ConsecDayRules.class)
					.setProjection(
							Projections
									.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("ruleName"))
									.add(Projections.property("description"))
									.add(Projections
											.property("any2IdleDaysBreakWk")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("ruleName")).list();
			Iterator<Object[]> it = consecDayRulesList.iterator();
			while (it.hasNext()) {
				Object[] consecDayRulesObj = (Object[]) it.next();
				consecDayRulesArray.add(consecDayRulesObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return consecDayRulesArray;*/
	}
	
	/**
	 * Get Consec Day Rules list for grid 
	 */
	@Override
	public List<ConsecDayRulesDto> getConsecDayRuleList() {
		logger.info("ConsecDayRulesDaoImpl -> getConsecDayRuleList");
		return sessionTemplate.selectList("consecDayRuleSqlMap.getConsecDayRuleList");
	}
	
	/**
	 * Get Consec Day Rule details list
	 */
	@Override
	public List<ConsecDayRulesDetailDto> getConsecDayRuleHeaderDetailsList(Long consecutiveDayRuleId, Date effectiveDate) {
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("consecutiveDayRuleId", consecutiveDayRuleId);
		param.put("effectiveDate", effectiveDate);
		List<ConsecDayRulesDetailDto> consecDayRulesDetailDto = new ArrayList<ConsecDayRulesDetailDto>();
		consecDayRulesDetailDto = sessionTemplate.selectList("consecDayRuleSqlMap.getConsecDayRuleHeaderDetailsList", param);
		return consecDayRulesDetailDto;
		
	}

	/**
	 * Get EffectiveDate List
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<Object> getConsecDayRuleEfectiveDateList(final Long consecutiveDayRuleId) {
		logger.info("ConsecDayRulesDaoImpl -> getConsecDayRuleEfectiveDateList"); // change to MyBatis
		Query resultQuery = entityManager.createNativeQuery("SELECT DISTINCT"
																+" t1.effective_date AS effectiveDate"
																+" FROM hg_consec_day_rule_detail t1"
																+" WHERE t1.idhg_consec_day_rule =:consecutiveDayRuleId"
																+" AND deleted = 0"
																+" ORDER BY"
																+" t1.effective_date DESC"
															);
		resultQuery.setParameter("consecutiveDayRuleId", consecutiveDayRuleId);
		return (List<Object>) resultQuery.getResultList();
	}


	/**
	 * To Save ConsecDay rule 
	 */
	@Override
	public ConsecDayRules saveOrUpdateConsecDayRules(ConsecDayRules consecDayRules) {
		logger.info("ConsecDayRulesDaoImpl -> saveOrUpdateConsecDayRules");
		return entityManager.merge(consecDayRules);
	}

	/**
	 * To Save ConsecDay rule Details
	 */
	@Override
	public ConsecDayRulesDetail saveOrUpdateConsecDayRuleHeaderDetails(ConsecDayRulesDetail consecDayRulesDetail) {
		logger.info("ConsecDayRulesDaoImpl -> saveOrUpdateConsecDayRuleHeaderDetails");
		return entityManager.merge(consecDayRulesDetail);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	
}
