package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.system.LocationDto;

public interface LocationService {

	List<LocationDto> getAllLocationDetails() throws Exception;

	LocationDto saveOrUpdateLocation(LocationDto locationDto) throws Exception;
	
	List<LocationComboDto> getLocationComboList(String filterParam) throws Exception;
}
