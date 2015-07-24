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

import com.capspay.dao.rules.ConsecDayRulesDao;
import com.capspay.model.rules.ConsecDayRules;

/**
 * DB layer for hg_consec_day_rule(ConsecDayRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ConsecDayRulesDaoImpl implements ConsecDayRulesDao {
	private static final Logger logger = LoggerFactory
			.getLogger(ConsecDayPayBandDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get Consec Day Rules list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getConsecDayRulesComboList() {
		logger.info("ConsecDayRulesDaoImpl -> getConsecDayRulesComboList");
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
		return consecDayRulesArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
