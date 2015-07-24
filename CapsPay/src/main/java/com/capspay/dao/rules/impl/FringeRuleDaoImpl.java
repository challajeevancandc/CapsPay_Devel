package com.capspay.dao.rules.impl;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.FringeRuleDao;
import com.capspay.model.rules.FringeRule;

/**
 * DB layer for fr_fringe_rule(FringeRule) table
 * 
 * @author svangara
 * 
 */
@Repository
public class FringeRuleDaoImpl implements FringeRuleDao {
	private static final Logger logger = LoggerFactory
			.getLogger(FringeRuleDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get Fringe Rule list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<FringeRule> getFringeRuleList() {
		logger.info("FringeRuleDaoImpl -> getFringeRuleList");
		return (List<FringeRule>) this.sessionFactory.getCurrentSession()
				.createCriteria(FringeRule.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("fringeCode"))
				.addOrder(Order.asc("fringeDescription")).list();
	}

	/**
	 * saving or update FringeRule data to database .
	 */
	@Override
	public FringeRule saveOrUpdateFringeRule(FringeRule fringeRule) {
		Serializable idfrFringeRule = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("FringeRuleDaoImpl -> saveOrUpdateFringeRule");
		try {
			// To update/delete FringeRule if idfrFringeRule is already exist
			if (fringeRule.getId() != null) {
				logger.info("FringeRuleDaoImpl -> Update FringeRule");
				session.update(fringeRule);
				idfrFringeRule = fringeRule.getId();
			} else { // save FringeRule in case of new or copy
				logger.info("FringeRuleDaoImpl -> save FringeRule");
				idfrFringeRule = session.save(fringeRule);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(FringeRule.class, idfrFringeRule);
		FringeRule fringeRuleObj = (FringeRule) obj;
		return fringeRuleObj;
	}

	/**
	 * Get Fringe Rule list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getFringeRuleComboList() {
		logger.info("FringeRuleDaoImpl -> getFringeRuleComboList");
		ArrayList<Object[]> fringeRuleArray = new ArrayList<Object[]>();
		try {
			List<Object[]> fringeRuleList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(FringeRule.class)
					.setProjection(
							Projections
									.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("fringeCode"))
									.add(Projections
											.property("fringeDescription")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("fringeCode")).setFirstResult(0)
					.setMaxResults(400).list();
			Iterator<Object[]> it = fringeRuleList.iterator();
			while (it.hasNext()) {
				Object[] fringeRuleObj = (Object[]) it.next();
				fringeRuleArray.add(fringeRuleObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return fringeRuleArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
