package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.LocationDao;
import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.model.system.Location;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.LocationService;

/**
 * This service class performs CRUD operation for the su_location table
 * 
 * @author svangara
 * 
 */
@Service(value = "locationService")
@Transactional
public class LocationServiceImpl extends ConcurrencyControllServiceUtility implements LocationService {
	private static final Logger logger = LoggerFactory.getLogger(LocationServiceImpl.class);

	@Autowired
	LocationDao locationDao;

	/**
	 * get all Location values from database and assign it to list of location
	 * dtos.
	 */
	@Override
	public List<LocationDto> getAllLocationDetails() throws Exception {
		try {
			List<Location> locationList = locationDao.getAllLocationDetails();
			logger.info("LocationServiceImpl -> getAllLocationDetails");
			List<LocationDto> result = new ArrayList<LocationDto>();
			for (Location location : locationList) {
				LocationDto locationDto = new LocationDto();
				BeanUtils.copyProperties(location, locationDto);
				result.add(locationDto);
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * adding Location values to database.
	 */
	@Override
	public LocationDto saveOrUpdateLocation(LocationDto locationDto) throws Exception {
		try {
			logger.info("LocationServiceImpl -> saveOrUpdateLocation");
			Location location = new Location();
			if (locationDto.getLocationId() != null && locationDto.getLocationId() > 0) {
				location = getEntityById(Location.class,locationDto.getLocationId());
				checkConcurrencyControl(location.getUpdateCount(),locationDto.getUpdateCount());
			}
			BeanUtils.copyProperties(locationDto, location);
			if (location.getLocationId() <= 0) {
				location.setLocationId(null);
				location.setUpdateCount(0);
			}
			else {
				location.setUpdateCount(locationDto.getUpdateCount() + 1);
		    }
			location = this.locationDao.saveOrUpdateLocation(location);
			BeanUtils.copyProperties(location, locationDto);
			return locationDto;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * Location combo values
	 */
	@Override
	public List<LocationComboDto> getLocationComboList(String filterParam) throws Exception {
		try {
			List<Location> locationList = locationDao.getLocationComboList(filterParam);
			logger.info("LocationServiceImpl -> getLocationComboList");
			List<LocationComboDto> locationComboDtoList = new ArrayList<LocationComboDto>();
			for (Location location : locationList) {
				LocationComboDto locationComboDto = new LocationComboDto();
				locationComboDto.setLocationId(location.getLocationId());
				locationComboDto.setLocationCode(location.getLocationCode());
				locationComboDto.setLocationName(location.getLocationName());
				locationComboDtoList.add(locationComboDto);
			}
			return locationComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setLocationDao(LocationDao locationDao) {
		this.locationDao = locationDao;
	}
}
