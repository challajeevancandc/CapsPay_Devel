package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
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

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Night Premium list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<NightPremium> getNightPremiumList() {
		logger.info("NightPremiumDaoImpl -> getNightPremiumList");
		return (List<NightPremium>) entityManager.createNamedQuery(NightPremium.GET_NIGHT_PREMIUM_LIST_BY_RULES).getResultList();
		
		/*logger.info("NightPremiumDaoImpl -> getNightPremiumList");
		return (List<NightPremium>) this.sessionFactory.getCurrentSession()
				.createCriteria(NightPremium.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("npName"))
				.addOrder(Order.asc("description")).list();*/
	}

	/**
	 * saving or update Night Premium data to database .
	 */
	@Override
	public NightPremium saveOrUpdateNightPremium(NightPremium nightPremium) {
		/*Serializable idnightPremium = null;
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
		return nightPremiumObj;*/
		
		return null;
	}

	/**
	 * Get NightPremium list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<NightPremium> getNightPremiumComboList() {
		List<NightPremium> nightPremiumComboList = new ArrayList<NightPremium>();
		logger.info("NightPremiumDaoImpl -> getNightPremiumComboList");
		try {
			return (List<NightPremium>) entityManager.createNamedQuery(NightPremium.GET_NIGHT_PREMIUM_COMBO_LIST_BY_RULES);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return nightPremiumComboList;
		
		/*logger.info("NightPremiumDaoImpl -> getNightPremiumComboList");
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
		return nightPremiumArray;*/
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
