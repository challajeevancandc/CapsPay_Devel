package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.LocationDao;
import com.capspay.dto.system.LocationDto;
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

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<LocationDto> getAllLocationDetails() {
		logger.info("LocationDaoImpl -> getAllLocationDetails");
		List<LocationDto> locationList = new ArrayList<LocationDto>();
		locationList = sessionTemplate.selectList("locationSqlMap.getLocationList");
		return locationList;
	}

	@Override
	public Location saveOrUpdateLocation(Location location) {
		logger.info("LocationDaoImpl -> saveOrUpdateLocation");
		location = entityManager.merge(location);
		return location;
	}

	@Override
	@SuppressWarnings("unchecked")
	public List<Location> getLocationComboList(String filterParam) {
		logger.info("LocationDaoImpl -> getLocationComboList");
		List<Location> arrayLocationComboList = new ArrayList<>();
		if(filterParam != null && !filterParam.isEmpty()) {
			arrayLocationComboList = this.getLocationComboListByCountry(filterParam);
		} else {
			arrayLocationComboList = entityManager.createNamedQuery(Location.GET_LOCATION_COMBO_LIST).getResultList();
		}
		return arrayLocationComboList;
	}
	
	public List<Location> getLocationComboListByCountry(String country) {
		logger.info("LocationDaoImpl -> getLocationComboListByCountry");
		return sessionTemplate.selectList("locationSqlMap.getLocationByCountry", country);
	}
	

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
