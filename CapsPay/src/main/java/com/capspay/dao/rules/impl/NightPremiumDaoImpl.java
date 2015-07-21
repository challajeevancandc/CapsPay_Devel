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

import com.capspay.dao.rules.NightPremiumDao;
import com.capspay.model.rules.NightPremium;

/**
 * DB layer for hg_night_premium(NightPremium) table
 * 
 * @author svangara
 * 
 */
@Repository
public class NightPremiumDaoImpl implements NightPremiumDao {
	private static final Logger logger = LoggerFactory
			.getLogger(NightPremiumDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get OT Rules list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getNightPremiumComboList() {
		logger.info("NightPremiumDaoImpl -> getNightPremiumComboList");
		ArrayList<Object[]> nightPremiumArray = new ArrayList<Object[]>();
		List<Object[]> nightPremiumList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(NightPremium.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("npName"))
								.add(Projections.property("description")))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("npName")).list();
		Iterator<Object[]> it = nightPremiumList.iterator();
		while (it.hasNext()) {
			Object[] nightPremiumObj = (Object[]) it.next();
			nightPremiumArray.add(nightPremiumObj);
		}
		return nightPremiumArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
