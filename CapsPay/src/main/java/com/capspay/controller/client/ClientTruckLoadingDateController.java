package com.capspay.controller.client;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Client Truck Loading Date Controller
 * @author svangara
 *
 */

@RestController
public class ClientTruckLoadingDateController {
	private static final Logger logger = LoggerFactory.getLogger(ClientTruckLoadingDateController.class);
	
	/**
	 * get all Client Truck Loading Date list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientTruckLoadingDateController/getClientTruckLoadingDateList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getClientTruckLoadingDateList(@RequestParam Long clientId) {
		try {
			logger.info("ClientTruckLoadingDateController -> getClientTruckLoadingDateList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Truck Loading Date
	 * 
	 */
	@RequestMapping(value = "/clientTruckLoadingDateController/saveOrUpdateClientTruckLoadingDate", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientTruckLoadingDate(@RequestBody Object object) {
		try {
			logger.info("ClientTruckLoadingDateController -> saveOrUpdateClientTruckLoadingDate");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
