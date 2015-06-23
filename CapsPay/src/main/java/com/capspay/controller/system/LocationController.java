package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.system.LocationDto;
import com.capspay.service.system.LocationService;

/**
 * This controller is used to perform CRUD operation on location table.
 * 
 * @author svangara
 *
 */

@RestController
public class LocationController {
	private static final Logger logger = LoggerFactory
			.getLogger(LocationController.class);

	@Autowired
	private LocationService locationService;

	@RequestMapping(value = "/locationController/getAllLocationValues", method = RequestMethod.GET)
	@ResponseBody
	public List<LocationDto> getAllLocationValues() {
		logger.info("LocationController -> getAllLocationValues");
		List<LocationDto> locationDtos = locationService
				.getAllLocationDetails();
		return locationDtos;
	}

	public void setLocationService(LocationService locationService) {
		this.locationService = locationService;
	}
}
