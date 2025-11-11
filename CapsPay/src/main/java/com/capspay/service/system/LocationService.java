package com.capspay.service.system;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.system.LocationDto;

public interface LocationService {

	List<LocationDto> getAllLocationDetails() throws Exception;

	LocationDto saveOrUpdateLocation(LocationDto locationDto) throws Exception;

	List<LocationComboDto> getLocationComboList(String filterParam) throws Exception;

	List<Map<String, Object>> getAllLocationsByParams(String filter, Integer rowCount, Integer startIndex) throws Exception;

	List<Map<String, Object>> getlocationlistByParams(String searchString, Integer eorId) throws Exception;

	String getCountryByLocationCode(String locationCode) throws Exception;
}
