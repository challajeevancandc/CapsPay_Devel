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
	 * Get Night Premium list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<NightPremium> getNightPremiumList() {
		logger.info("NightPremiumDaoImpl -> getNightPremiumList");
		return (List<NightPremium>) this.sessionFactory.getCurrentSession()
				.createCriteria(NightPremium.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("npName"))
				.addOrder(Order.asc("description")).list();
	}

	/**
	 * saving or update Night Premium data to database .
	 */
	@Override
	public NightPremium saveOrUpdateNightPremium(NightPremium nightPremium) {
		Serializable idnightPremium = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("NightPremiumDaoImpl -> saveOrUpdateNightPremium");
		try {
			// To update/delete NightPremium if idnightPremium is already exist
			if (nightPremium.getId() != null) {
				logger.info("NightPremiumDaoImpl -> Update NightPremium");
				session.update(nightPremium);
				idnightPremium = nightPremium.getId();
			} else { // save NightPremium in case of new or copy
				logger.info("NightPremiumDaoImpl -> save NightPremium");
				idnightPremium = session.save(nightPremium);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(NightPremium.class, idnightPremium);
		NightPremium nightPremiumObj = (NightPremium) obj;
		return nightPremiumObj;
	}

	/**
	 * Get NightPremium list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getNightPremiumComboList() {
		logger.info("NightPremiumDaoImpl -> getNightPremiumComboList");
		ArrayList<Object[]> nightPremiumArray = new ArrayList<Object[]>();
		try {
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
		} catch (Exception e) {
			e.printStackTrace();
		}
		return nightPremiumArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
