package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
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

	@Override
	@Transactional(readOnly = true)
	public List<LocationDto> getAllLocationDetails() throws Exception {
		logger.info("LocationServiceImpl -> getAllLocationDetails");
		try {
			List<LocationDto> locationList = locationDao.getAllLocationDetails();
			return locationList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public LocationDto saveOrUpdateLocation(LocationDto locationDto) throws Exception {
		logger.info("LocationServiceImpl -> saveOrUpdateLocation");
		try {
			Location location = new Location();
			if (locationDto.getLocationId() != null && locationDto.getLocationId() > 0) {
				location = getEntityById(Location.class, locationDto.getLocationId());
				checkConcurrencyControl(location.getUpdateCount(), locationDto.getUpdateCount());
			}
			if (locationDto.getCountry().equalsIgnoreCase("US") && locationDto.getDeleted() == 0) {
			AddressVerificationData avd = new AddressVerificationData();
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

			avd = addressVerificationService.geoCodeAddressNew(avd);

			if (avd.isGeoCoded()) {
				locationDto.setAddress1(avd.getNormalizedAddress1());
				if (locationDto.getCity().equals(ApplicationConstants.EMPTY_STRING)) {
					locationDto.setCity(avd.getNormalizedCity());
				}
				locationDto.setState(avd.getNormalizedState());
				locationDto.setZip(avd.getNormalizedZip());
				locationDto.setGeocode(avd.getLocationCode());
				locationDto.setMunicipalityCode(avd.getMunicipalityCode());
				locationDto.setSchoolDistrictCode(avd.getSchoolDistrictCode());
				locationDto.setTransitDistrictCode(avd.getTransitDistrictCode());
			} else {
				throw new Exception(
						"Not able to geocode address. Please verify");
			}
			}
			BeanUtils.copyProperties(locationDto, location);
			if (location.getLocationId() == null || location.getLocationId() <= 0) {
				location.setLocationId(null);
				location.setUpdateCount(0);
			} else {
				location.setUpdateCount(locationDto.getUpdateCount() + 1);
			}
			location.setUpdateDatetime(new Date());
			location = this.locationDao.saveOrUpdateLocation(location);
			BeanUtils.copyProperties(location, locationDto);
			return locationDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<LocationComboDto> getLocationComboList(String filterParam) throws Exception {
		logger.info("LocationServiceImpl -> getLocationComboList");
		try {
			List<Location> locationList = locationDao.getLocationComboList(filterParam);
			List<LocationComboDto> locationComboDtoList = new ArrayList<LocationComboDto>();
			for (Location location : locationList) {
				LocationComboDto locationComboDto = new LocationComboDto();
				locationComboDto.setLocationId(location.getLocationId());
				locationComboDto.setLocationCode(location.getLocationCode());
				locationComboDto.setLocationName(location.getLocationName());
				locationComboDto.setCity(location.getCity());
				locationComboDto.setState(location.getLocationState());
				locationComboDto.setZip(location.getZip());
				locationComboDto.setCountry(location.getCountry());
				locationComboDto.setGeocode(location.getGeocode());
				locationComboDtoList.add(locationComboDto);
			}
			return locationComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<Map<String, Object>> getAllLocationsByParams(String filter, Integer rowCount, Integer startIndex) throws Exception {
		return locationDao.getAllLocationsByParams(filter, rowCount, startIndex);
	}

	public void setLocationDao(LocationDao locationDao) {
		this.locationDao = locationDao;
	}
}
