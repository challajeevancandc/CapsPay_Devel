package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.system.LocationDto;

public interface LocationService {

	List<LocationDto> getAllLocationDetails();

	LocationDto saveOrUpdateLocation(LocationDto locationDto);
	
	List<LocationComboDto> getLocationComboList(String filterParam);
}
