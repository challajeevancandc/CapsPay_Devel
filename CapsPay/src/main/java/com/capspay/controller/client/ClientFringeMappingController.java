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
 * Client Fringe Mapping Controller
 * @author svangara
 *
 */

@RestController
public class ClientFringeMappingController {
	private static final Logger logger = LoggerFactory.getLogger(ClientFringeMappingController.class);
	
	/**
	 * get all Client Fringe Mapping list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientFringeMappingController/getClientFringeMappingList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getClientFringeMappingList(@RequestParam Long clientId, @RequestParam Long fringeRuleId) {
		try {
			logger.info("ClientFringeMappingController -> getClientFringeMappingList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Fringe Mapping
	 * 
	 */
	@RequestMapping(value = "/clientFringeMappingController/saveOrUpdateClientFringeMapping", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientFringeMapping(@RequestBody Object object) {
		try {
			logger.info("ClientFringeMappingController -> saveOrUpdateClientFringeMapping");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
