package com.capspay.dao.system.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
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
	private static final Logger logger = LoggerFactory
			.getLogger(TrackingKeySetDaoImpl.class);
	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<TrackingKeySet> getTrackingKeySetList() {
		logger.info("TrackingKeySetDaoImpl -> getTrackingKeySetList");
		return (List<TrackingKeySet>) this.sessionFactory.getCurrentSession()
				.createCriteria(TrackingKeySet.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("setName")).addOrder(Order.asc("tk1Name"))
				.list();
	}

	/**
	 * saving or update tracking key set data to database .
	 */
	@Override
	public TrackingKeySet saveOrUpdateTrackingKeySet(
			TrackingKeySet trackingKeySet) {
		Serializable idtrackingKeySet = null;
		logger.info("TrackingKeySetDaoImpl -> saveOrUpdateTrackingKeySet");
		Session session = this.sessionFactory.getCurrentSession();
		try {
			// To update/delete tracking key set if idtrackingKeySet is already
			// exist
			if (trackingKeySet.getId() != null) {
				logger.info("TrackingKeySetDaoImpl -> Update TrackingKeySet");
				session.update(trackingKeySet);
				idtrackingKeySet = trackingKeySet.getId();
			} else { // save tracking Key Set in case of new or copy
				logger.info("TrackingKeySetDaoImpl -> save TrackingKeySet");
				idtrackingKeySet = session.save(trackingKeySet);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(TrackingKeySet.class, idtrackingKeySet);
		TrackingKeySet trackingKeySetObj = (TrackingKeySet) obj;
		return trackingKeySetObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
