package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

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

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;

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

	@Override
	public List<Map<String, Object>> getAllLocationsByParams(String filter, Integer rowCount, Integer startIndex) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("filter", filter);
		params.put("rowCount", rowCount);
		params.put("startIndex", startIndex);
		return externalRSessionTemplate.selectList("locationSqlMap.getAllLocationsByParams", params);
	}
	@Override
	public List<Map<String, Object>> getlocationlistByParams(String searchString, Integer eorId) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("searchString", searchString);
		params.put("eorId", eorId);
		return externalRSessionTemplate.selectList("locationSqlMap.getlocationlistByParams", params);
	}

	@Override
	public String getCountryByLocationCode(String locationCode) throws Exception{
		return externalRSessionTemplate.selectOne("locationSqlMap.getCountryByLocationCode", locationCode);
	}
	

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
