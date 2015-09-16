package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.OTLongDayRuleDao;
import com.capspay.model.rules.OtLongDayRule;

/**
 * DB layer for hg_rule_long_day(OTLongDayRule) table
 * 
 * @author svangara
 * 
 */
@Repository
public class OTLongDayRuleDaoImpl implements OTLongDayRuleDao {
	private static final Logger logger = LoggerFactory
			.getLogger(OTLongDayRuleDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get OT Long Day Rule list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<OtLongDayRule> getOTLongDayRuleComboList() {
		List<OtLongDayRule> otLongDayRuleComboList = new ArrayList<OtLongDayRule>();
		logger.info("OTLongDayRuleDaoImpl -> getOTLongDayRuleComboList");
		try {
			return (List<OtLongDayRule>) entityManager.createNamedQuery(OtLongDayRule.GET_OT_LONG_DAY_RULE_COMBO_LIST_BY_RULES).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otLongDayRuleComboList;
		
		/*logger.info("OTLongDayRuleDaoImpl -> getOTLongDayRuleComboList");
		ArrayList<Object[]> otLongDayRuleArray = new ArrayList<Object[]>();
		try {
			List<Object[]> otLongDayRuleList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(OTLongDayRule.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("longDayName"))
									.add(Projections.property("description")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("longDayName"))
					.addOrder(Order.asc("description")).list();
			Iterator<Object[]> it = otLongDayRuleList.iterator();
			while (it.hasNext()) {
				Object[] otLongDayRuleObj = (Object[]) it.next();
				otLongDayRuleArray.add(otLongDayRuleObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otLongDayRuleArray;*/
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
