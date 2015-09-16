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
 * Client OT Premium Multiplier Controller
 * @author svangara
 *
 */

@RestController
public class ClientOTPremiumMultiplierController {
	private static final Logger logger = LoggerFactory.getLogger(ClientOTPremiumMultiplierController.class);
	
	/**
	 * get all Client OT Premium Multipliers list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientOTPremiumMultiplierController/getClientOTPremiumMultiplierList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getClientOTPremiumMultiplierList(@RequestParam Long clientId, @RequestParam Integer year) {
		try {
			logger.info("ClientOTPremiumMultiplierController -> getClientOTPremiumMultiplierList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client OT Premium Multiplier
	 * 
	 */
	@RequestMapping(value = "/clientOTPremiumMultiplierController/saveOrUpdateClientOTPremiumMultiplier", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientOTPremiumMultiplier(@RequestBody Object object) {
		try {
			logger.info("ClientOTPremiumMultiplierController -> saveOrUpdateClientOTPremiumMultiplier");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
