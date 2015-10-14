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
import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.capspay.service.system.LocationService;
import com.capspay.utils.ApplicationConstants;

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

	@Autowired
	SymmetryAddressVerificationService addressVerificationService;
	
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
			AddressVerificationData avd  = new AddressVerificationData();
			avd.setOriginalAddress1(locationDto.getAddress1());
			avd.setOriginalAddress2(ApplicationConstants.EMPTY_STRING);
			avd.setOriginalCity(locationDto.getCity());
			avd.setOriginalState(locationDto.getState());
			avd.setOriginalZip(locationDto.getZip());
			
			avd.setOriginalAddress(locationDto.getAddress1()
					+ ApplicationConstants.STR_COMMA_SPACE
					+ ApplicationConstants.EMPTY_STRING
					+ ApplicationConstants.STR_COMMA_SPACE
					+ locationDto.getCity()
					+ ApplicationConstants.STR_COMMA_SPACE
					+ locationDto.getState()
					+ ApplicationConstants.STR_COMMA_SPACE
					+ locationDto.getZip());
		
			avd = addressVerificationService.geoCodeAddress(avd);
			
			if (avd.isGeoCoded()) {
				locationDto.setAddress1(avd.getNormalizedAddress1());
				locationDto.setCity(avd.getNormalizedCity());
				locationDto.setState(avd.getNormalizedState());
				locationDto.setZip(avd.getNormalizedZip());
				locationDto.setGeocode(avd.getLocationCode());
				locationDto.setMunicipalityCode(avd.getMunicipalityCode());
				locationDto.setSchoolDistrictCode(avd.getSchoolDistrictCode());
				locationDto.setTransitDistrictCode(avd.getTransitDistrictCode());
			} else {
				throw new Exception("Not able to geacode address. Please verify");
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
