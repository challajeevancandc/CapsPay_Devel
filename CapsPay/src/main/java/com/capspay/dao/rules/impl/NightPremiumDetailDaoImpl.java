package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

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
	private static final Logger logger = LoggerFactory.getLogger(NightPremiumDetailDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Night Premium Detail list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<NightPremiumDetail> getNightPremiumDetailList(Integer nightPremiumId) {
		logger.info("NightPremiumDetailDaoImpl -> getNightPremiumDetailList");
		List<NightPremiumDetail> nightPremiumDetailList = new ArrayList<NightPremiumDetail>();
		try {
			Query resultQuery = entityManager.createNamedQuery(NightPremiumDetail.GET_NIGHT_PREMIUM_DETAIL_LIST_BY_NIGHT_PREMIUM);
			resultQuery.setParameter("nightPremiumId", nightPremiumId);
			nightPremiumDetailList =  resultQuery.getResultList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return nightPremiumDetailList;
	}

	/**
	 * saving or update Night Premium Detail data to database .
	 */
	@Override
	public NightPremiumDetail saveOrUpdateNightPremiumDetail(NightPremiumDetail nightPremiumDetail) {
		logger.info("NightPremiumDetailDaoImpl -> saveOrUpdateNightPremiumDetail");
		try {
			nightPremiumDetail = entityManager.merge(nightPremiumDetail);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return nightPremiumDetail;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
