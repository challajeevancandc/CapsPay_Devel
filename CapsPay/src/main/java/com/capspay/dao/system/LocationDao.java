package com.capspay.dao.system;

import java.util.List;
import java.util.Map;

import com.capspay.dto.system.LocationDto;
import com.capspay.model.system.Location;

public interface LocationDao {

	List<LocationDto> getAllLocationDetails();

	Location saveOrUpdateLocation(Location location);

	List<Location> getLocationComboList(String filterParam);

	List<Map<String, Object>> getAllLocationsByParams(String filter, Integer rowCount, Integer startIndex) throws Exception;

	List<Map<String, Object>> getlocationlistByParams(String searchString, Integer eorId) throws Exception;

	String getCountryByLocationCode(String locationCode) throws Exception;
}
