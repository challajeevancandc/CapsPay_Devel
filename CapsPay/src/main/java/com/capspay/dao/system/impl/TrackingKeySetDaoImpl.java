package com.capspay.dao.system.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.TrackingKeySetDao;
import com.capspay.model.system.TrackingKeySet;

/**
 * DB layer for the Tracking Key Set table
 * 
 * @author svangara
 * 
 */
@Repository
public class TrackingKeySetDaoImpl implements TrackingKeySetDao {
	private static final Logger logger = LoggerFactory.getLogger(TrackingKeySetDaoImpl.class);
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<TrackingKeySet> getTrackingKeySetList() {
		logger.info("TrackingKeySetDaoImpl -> getTrackingKeySetList");
		return (List<TrackingKeySet>) entityManager.createNamedQuery(TrackingKeySet.GET_TRACKING_KEY_SET_LIST_BY_EOR).getResultList();
	}

	/**
	 * saving or update tracking key set data to database .
	 */
	@Override
	public TrackingKeySet saveOrUpdateTrackingKeySet(TrackingKeySet trackingKeySet) {
		logger.info("TrackingKeySetDaoImpl -> save TrackingKeySet");
		trackingKeySet = entityManager.merge(trackingKeySet);
		return trackingKeySet;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}


}
