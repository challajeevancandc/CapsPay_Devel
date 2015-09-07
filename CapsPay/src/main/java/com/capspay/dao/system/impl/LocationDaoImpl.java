package com.capspay.dao.system.impl;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.LocationDao;
import com.capspay.model.eor.BillingSui;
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
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<Location> getAllLocationDetails() {
		logger.info("LocationDaoImpl -> getAllLocationDetails");
		return (List<Location>) entityManager.createNamedQuery(Location.GET_LOCATION_LIST_BY_EOR);
		/*return (List<Location>) this.sessionFactory.getCurrentSession()
				.createCriteria(Location.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("locCode")).addOrder(Order.asc("locName"))
				.addOrder(Order.asc("locState"))
				.addOrder(Order.asc("locLocalTaxCode")).list();*/
	}

	/**
	 * saving or update Location data to database .
	 */
	@Override
	public Location saveOrUpdateLocation(Location location) {
		/*Serializable idLocation = null;
		logger.info("LocationDaoImpl -> saveOrUpdateLocation");
		Session session = this.sessionFactory.getCurrentSession();
		try {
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
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(Location.class, idLocation);
		Location locationObj = (Location) obj;
		return locationObj;*/
		return null;
	}

	/**
	 * to get the all Location Combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Location> getLocationComboList(String filterParam) {
		List<Location> arrayLocation = new ArrayList<Location>();
		logger.info("LocationDaoImpl -> getLocationComboList");
		try {
			return (List<Location>) entityManager.createNamedQuery(Location.GET_LOCATION_COMBO_LIST_BY_EOR);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return arrayLocation;
	}


}
