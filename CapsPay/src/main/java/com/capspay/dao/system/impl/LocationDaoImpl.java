package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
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
	
	private static final Logger logger = LoggerFactory.getLogger(LocationDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<Location> getAllLocationDetails() {
		List<Location> arrayLocation = new ArrayList<Location>();
		logger.info("LocationDaoImpl -> getAllLocationDetails");
		try {
			arrayLocation = entityManager.createNamedQuery(Location.GET_LOCATION_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return arrayLocation;
	}

	/**
	 * saving or update Location data to database .
	 */
	@Override
	public Location saveOrUpdateLocation(Location location) {
		logger.info("LocationDaoImpl -> saveOrUpdateLocation");
		try {
			location = entityManager.merge(location);
		} catch (Exception e) {
			e.printStackTrace();
		}
		
		return location;
	}

	/**
	 * to get the all Location Combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Location> getLocationComboList(String filterParam) {
		List<Location> arrayLocationComboList = new ArrayList<Location>();
		logger.info("LocationDaoImpl -> getLocationComboList");
		try {
			arrayLocationComboList = entityManager.createNamedQuery(Location.GET_LOCATION_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return arrayLocationComboList;
	}


}
