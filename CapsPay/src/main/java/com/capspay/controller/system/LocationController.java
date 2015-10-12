package com.capspay.controller.system;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.service.system.LocationService;

/**
 * This controller is used to perform CRUD operation on location table.
 * 
 * @author svangara
 * 
 */

@RestController
public class LocationController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(LocationController.class);

	@Autowired
	private LocationService locationService;

	@RequestMapping(value = "/locationController/getAllLocationValues", method = RequestMethod.GET)
	@ResponseBody
	public List<LocationDto> getAllLocationValues() throws Exception {
		List<LocationDto> locationDtos = new ArrayList<LocationDto>();
		logger.info("LocationController -> getAllLocationValues");
		try {
			locationDtos = locationService.getAllLocationDetails();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return locationDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// su_location(Location) table data
	@RequestMapping(value = "/locationController/saveOrUpdateLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	LocationDto saveOrUpdateLocation(@RequestBody LocationDto locationDto) throws Exception {
		try {
			logger.info("LocationController -> saveOrUpdateLocation");
			locationDto = this.locationService.saveOrUpdateLocation(locationDto);
			return locationDto;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * this return all Location Combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/locationController/getLocationComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<LocationComboDto> getLocationComboList(String filterParam) throws Exception {
		List<LocationComboDto> locationComboDtoList = null;
		try {
			logger.info("LocationController -> getLocationComboList");
			locationComboDtoList = this.locationService.getLocationComboList(filterParam);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return locationComboDtoList;
	}
	
	public void setLocationService(LocationService locationService) {
		this.locationService = locationService;
	}
}
