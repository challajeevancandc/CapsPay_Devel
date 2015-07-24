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

import com.capspay.dao.rules.RestViolationRulesDao;
import com.capspay.model.rules.RestViolationRules;

/**
 * DB layer for hg_rest_violation_rule(RestViolationRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class RestViolationRulesDaoImpl implements RestViolationRulesDao {
	private static final Logger logger = LoggerFactory
			.getLogger(RestViolationRulesDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get Rest Violation Rules list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getRestViolationRulesComboList() {
		logger.info("RestViolationRulesDaoImpl -> getRestViolationRulesComboList");
		ArrayList<Object[]> restViolationRulesArray = new ArrayList<Object[]>();
		try {
			List<Object[]> restViolationRulesList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(RestViolationRules.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("ruleName"))
									.add(Projections.property("description")))
					.add(Restrictions.ne("deleted", 1))
					.add(Restrictions.eq("isActive", 1))
					.addOrder(Order.asc("ruleName")).list();
			Iterator<Object[]> it = restViolationRulesList.iterator();
			while (it.hasNext()) {
				Object[] restViolationRulesObj = (Object[]) it.next();
				restViolationRulesArray.add(restViolationRulesObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return restViolationRulesArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
