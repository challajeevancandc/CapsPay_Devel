package com.capspay.dao.rules.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.NightPremiumDetailDao;
import com.capspay.model.rules.NightPremiumDetail;

/**
 * DB layer for hg_night_premium_detail(NightPremiumDetail) table
 * 
 * @author svangara
 * 
 */
@Repository
public class NightPremiumDetailDaoImpl implements NightPremiumDetailDao {
	private static final Logger logger = LoggerFactory
			.getLogger(NightPremiumDetailDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Night Premium Detail list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<NightPremiumDetail> getNightPremiumDetailList(
			Long idnightPremium) {
		logger.info("NightPremiumDetailDaoImpl -> getNightPremiumDetailList");
		return (List<NightPremiumDetail>) entityManager.createNamedQuery(NightPremiumDetail.GET_NIGHT_PREMIUM_DETAIL_LIST_BY_RULES).getResultList();
		
		/*logger.info("NightPremiumDetailDaoImpl -> getNightPremiumDetailList");
		return (List<NightPremiumDetail>) this.sessionFactory
				.getCurrentSession().createCriteria(NightPremiumDetail.class)
				.add(Restrictions.eq("idnightPremium", idnightPremium))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("calledToWorkBegin"))
				.addOrder(Order.asc("calledToWorkEnd"))
				.addOrder(Order.asc("workDayStartBegin"))
				.addOrder(Order.asc("workDayStartEnd")).list();*/
	}

	/**
	 * saving or update Night Premium Detail data to database .
	 */
	@Override
	public NightPremiumDetail saveOrUpdateNightPremiumDetail(
			NightPremiumDetail nightPremiumDetail) {
		/*Serializable idnightPremiumDetail = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("NightPremiumDetailDaoImpl -> saveOrUpdateNightPremiumDetail");
		try {
			// To update/delete NightPremiumDetail if idnightPremiumDetail is
			// already
			// exist
			if (nightPremiumDetail.getId() != null) {
				logger.info("NightPremiumDetailDaoImpl -> Update NightPremiumDetail");
				session.update(nightPremiumDetail);
				idnightPremiumDetail = nightPremiumDetail.getId();
			} else { // save NightPremiumDetail in case of new or copy
				logger.info("NightPremiumDetailDaoImpl -> save NightPremiumDetail");
				idnightPremiumDetail = session.save(nightPremiumDetail);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session
				.get(NightPremiumDetail.class, idnightPremiumDetail);
		NightPremiumDetail nightPremiumDetailObj = (NightPremiumDetail) obj;
		return nightPremiumDetailObj;*/
		
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
