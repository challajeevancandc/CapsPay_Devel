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

import com.capspay.dao.rules.OTRulesDao;
import com.capspay.model.rules.OTRules;

/**
 * DB layer for hg_rule(OTRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class OTRulesDaoImpl implements OTRulesDao {
	private static final Logger logger = LoggerFactory
			.getLogger(OTRulesDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get OT Rules list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getOTRulesComboList() {
		logger.info("OTRulesDaoImpl -> getOTRulesComboList");
		ArrayList<Object[]> otRulesArray = new ArrayList<Object[]>();
		try {
			List<Object[]> otRulesList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(OTRules.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("ruleName"))
									.add(Projections.property("description")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("ruleName")).list();
			Iterator<Object[]> it = otRulesList.iterator();
			while (it.hasNext()) {
				Object[] otRulesObj = (Object[]) it.next();
				otRulesArray.add(otRulesObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otRulesArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
