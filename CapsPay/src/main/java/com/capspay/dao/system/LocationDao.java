/**
 * 
 */
package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.Location;

/**
 * @author svangara
 * 
 */
public interface LocationDao {

	List<Location> getAllLocationDetails();

	Location saveOrUpdateLocation(Location location);
}
