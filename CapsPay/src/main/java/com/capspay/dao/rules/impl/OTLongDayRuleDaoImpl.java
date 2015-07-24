package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.OTLongDayRuleDao;
import com.capspay.model.rules.OTLongDayRule;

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

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get OT Long Day Rule list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getOTLongDayRuleComboList() {
		logger.info("OTLongDayRuleDaoImpl -> getOTLongDayRuleComboList");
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
		return otLongDayRuleArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
