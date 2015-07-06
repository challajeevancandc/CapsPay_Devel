package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.LocationDto;

public interface LocationService {

	List<LocationDto> getAllLocationDetails();

	LocationDto saveOrUpdateLocation(LocationDto locationDto);
}
