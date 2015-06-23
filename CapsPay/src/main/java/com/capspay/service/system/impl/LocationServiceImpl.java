package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.LocationDao;
import com.capspay.dto.system.LocationDto;
import com.capspay.model.system.Location;
import com.capspay.service.system.LocationService;

/**
 * This service class performs CRUD operation for the su_location table
 * 
 * @author svangara
 *
 */
@Service(value = "locationService")
@Transactional
public class LocationServiceImpl implements LocationService {

	@Autowired
	LocationDao locationDao;

	/**
	 * get all Location values from database and assign it to list of location
	 * dtos.
	 */
	@Override
	public List<LocationDto> getAllLocationDetails() {
		List<Location> locationList = locationDao.getAllLocationDetails();
		List<LocationDto> result = new ArrayList<LocationDto>();
		for (Location location : locationList) {
			LocationDto locationDto = new LocationDto();
			BeanUtils.copyProperties(location, locationDto);
			result.add(locationDto);
		}
		return result;
	}

	public void setLocationDao(LocationDao locationDao) {
		this.locationDao = locationDao;
	}
}
