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

import com.capspay.dao.rules.MPRulesDao;
import com.capspay.model.rules.MPRules;

/**
 * DB layer for hg_meal_penalty(MPRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class MPRulesDaoImpl implements MPRulesDao {
	private static final Logger logger = LoggerFactory
			.getLogger(MPRulesDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get MP Rules list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getMPRulesComboList() {
		logger.info("MPRulesDaoImpl -> getMPRulesComboList");
		ArrayList<Object[]> mpRulesArray = new ArrayList<Object[]>();
		try {
			List<Object[]> mpRulesList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(MPRules.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("mpName"))
									.add(Projections.property("description")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("id")).addOrder(Order.asc("mpName"))
					.addOrder(Order.asc("description")).list();
			Iterator<Object[]> it = mpRulesList.iterator();
			while (it.hasNext()) {
				Object[] mpRulesObj = (Object[]) it.next();
				mpRulesArray.add(mpRulesObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return mpRulesArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
