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

import com.capspay.dao.system.LocationDao;
import com.capspay.model.system.Location;

/**
 * DB layer for the su_location table
 * 
 * @author svangara
 * 
 */

@Repository
public class LocationDaoImpl implements LocationDao {
	private static final Logger logger = LoggerFactory
			.getLogger(LocationDaoImpl.class);
	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<Location> getAllLocationDetails() {
		logger.info("LocationDaoImpl -> getAllLocationDetails");
		return (List<Location>) this.sessionFactory.getCurrentSession()
				.createCriteria(Location.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("locCode")).addOrder(Order.asc("locName"))
				.addOrder(Order.asc("locState"))
				.addOrder(Order.asc("locLocalTaxCode")).list();
	}

	/**
	 * saving or update Location data to database .
	 */
	@Override
	public Location saveOrUpdateLocation(Location location) {
		Serializable idLocation = null;
		logger.info("LocationDaoImpl -> saveOrUpdateLocation");
		Session session = this.sessionFactory.getCurrentSession();
		// To update/delete Location if idLocation is already
		// exist
		if (location.getId() != null) {
			logger.info("LocationDaoImpl -> Update Location");
			session.update(location);
			idLocation = location.getId();
		} else { // save Location in case of new or copy
			logger.info("LocationDaoImpl -> save Location");
			idLocation = session.save(location);
		}
		Object obj = session.get(Location.class, idLocation);
		Location locationObj = (Location) obj;
		return locationObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
