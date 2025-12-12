package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import com.capspay.dao.common.CommonDao;
import com.capspay.service.redis.RedisService;
import com.capspay.utils.CommonUtil;
import org.apache.commons.lang3.exception.ExceptionUtils;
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

	@Autowired
	RedisService redisService;

	@Autowired
	CommonDao commonDao;

	@Override
	@Transactional(readOnly = true)
	public List<LocationDto> getAllLocationDetails() throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			Map<Integer, LocationDto> locationMap = new LinkedHashMap<>();
			List<LocationDto> locationDtos = new ArrayList<LocationDto>();
			//if(redisService.isRedisConnected()) {
			if(false){
				try {
					locationMap = redisService.getCachedEntity("locations", LocationDto.class);
				}catch(Exception e){
					commonDao.saveAPILog(methodName, "Exception", "Exception while fetching the data from cache "+ ExceptionUtils.getStackTrace(e), "");
				}
				if (locationMap != null && !locationMap.isEmpty()) {
					locationDtos = locationMap.values().stream()
							.sorted(Comparator.comparing(LocationDto::getLocationCode)
									.thenComparing(LocationDto::getLocationName)
									.thenComparing(LocationDto::getLocationState)
									.thenComparing(LocationDto::getLocationLocalTaxCode))
							.collect(Collectors.toList());
				}else{
					locationDtos = locationDao.getAllLocationDetails();
					commonDao.saveAPILog(methodName, "fetchLocations", "Unable to fetch data from Redis, data fetched from Database", "");
						locationMap = locationDtos.stream()
								.collect(Collectors.toMap(LocationDto::getLocationId, e -> e));
						redisService.addEntityInCache("locations", locationMap);
				}
		    }else{
				locationDtos = locationDao.getAllLocationDetails();
					commonDao.saveAPILog(methodName, "fetchLocations", "Unable to fetch data from Redis, data fetched from Database", "");
				if(redisService.isRedisConnected()) {
					locationMap = locationDtos.stream()
							.collect(Collectors.toMap(LocationDto::getLocationId, e -> e));
					redisService.addEntityInCache("locations", locationMap);
				}
			}
			return locationDtos;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public LocationDto saveOrUpdateLocation(LocationDto locationDto) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Integer isNewRecord = 0;
		try {
			if(CommonUtil.nullCheck(locationDto.getLocationId()) ==0){
				isNewRecord = 1;
			}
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
			if(redisService.isRedisConnected()) {
				if (isNewRecord == 1) {
					Map<Integer, LocationDto> locationMap = new LinkedHashMap<>();
					List<LocationDto> locationDtos = new ArrayList<LocationDto>();
					locationMap = redisService.getCachedEntity("locations", LocationDto.class);
					if (locationMap != null && !locationMap.isEmpty()) {
						locationDtos = locationMap.values().stream().collect(Collectors.toList());
						locationDto.setRowNum(locationDtos.get(locationDtos.size() - 1).getRowNum() + 1);
						redisService.addKeyInCache("locations", locationDto.getLocationId(), locationDto);
					}
				} else if (locationDto.getDeleted() == 1) {
					redisService.deleteCachedKey("locations", locationDto.getLocationId());
				} else {
					LocationDto locationObj = redisService.getCachedKey("locations", locationDto.getLocationId(), LocationDto.class);
					if (locationObj != null) {
						locationDto.setRowNum(locationObj.getRowNum());
						redisService.updateCachedKey("locations", locationDto.getLocationId(), locationDto);
					}
				}
			}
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
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Map<Integer, LocationDto> locationMap = null;
		if(redisService.isRedisConnected()) {
			try {
				locationMap = redisService.getCachedEntity("locations", LocationDto.class);
			}catch (Exception e) {
				commonDao.saveAPILog(methodName, "Exception", "Exception while fetching the data from cache " + ExceptionUtils.getStackTrace(e), "");
			}
		List<LocationDto> filteredLocations;
		String searchFilter = (filter == null || filter.trim().isEmpty()) ? null : filter.trim().toLowerCase();
			List<Map<String, Object>> result = new ArrayList<>();
		if (locationMap != null && !locationMap.isEmpty()) {
			Integer totalCount = (int) locationMap.values().stream()
					.filter(location ->
							location.getIsHideOnExternal() == 0 &&
									(searchFilter == null || (location.getLocationName() != null && location.getLocationName().toLowerCase().contains(searchFilter)))
					).count();
			filteredLocations = locationMap.values().stream()
					.filter(location ->
							location.getIsHideOnExternal() == 0 &&
									(searchFilter == null || (location.getLocationName() != null && location.getLocationName().toLowerCase().contains(searchFilter)))
					)
					.sorted(Comparator.comparing(LocationDto::getLocationCode))
					.skip(((startIndex != null ? startIndex : 1) - 1L) * (rowCount != null ? rowCount : 50))
					.limit(rowCount != null ? rowCount : 50)
					.collect(Collectors.toList());
			 result = filteredLocations.stream()
					.map(location -> {
						Map<String, Object> map = new HashMap<>();
						map.put("locationId", location.getLocationId());
						map.put("locationCode", location.getLocationCode());
						map.put("locationName", location.getLocationName());
						map.put("state", location.getLocationState());
						map.put("country", location.getCountry());
						map.put("zip", location.getZip());
						map.put("totalCount", totalCount);
						return map;
					})
					.collect(Collectors.toList());
		}else{
			commonDao.saveAPILog(methodName, "fetchLocationsByParams", "Unable to fetch data from Redis, data fetched from Database", "");
			result = locationDao.getAllLocationsByParams(filter, rowCount, startIndex);
		}
			return result;
		}else {
			commonDao.saveAPILog(methodName, "fetchLocationsByParams", "Unable to fetch data from Redis, data fetched from Database", "");
			return locationDao.getAllLocationsByParams(filter, rowCount, startIndex);
		}
	}

	@Override
	public List<Map<String, Object>> getlocationlistByParams(String searchString, Integer eorId) throws Exception {
		List<Map<String, Object>> result = new ArrayList<>();
		result = locationDao.getlocationlistByParams(searchString, eorId);
		return result;
	}

	@Override
	public String getCountryByLocationCode(String locationCode) throws Exception {
		return locationDao.getCountryByLocationCode(locationCode);
	}

	public void setLocationDao(LocationDao locationDao) {
		this.locationDao = locationDao;
	}
}
