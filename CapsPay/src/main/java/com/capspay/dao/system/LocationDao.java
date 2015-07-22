package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.Location;

public interface LocationDao {

	List<Location> getAllLocationDetails();

	Location saveOrUpdateLocation(Location location);
	
	List<Object[]> getLocationComboList(String filterParam);
}
