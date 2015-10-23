package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.LocationDto;
import com.capspay.model.system.Location;

public interface LocationDao {

	List<LocationDto> getAllLocationDetails();

	Location saveOrUpdateLocation(Location location);
	
	List<Location> getLocationComboList(String filterParam);
}
