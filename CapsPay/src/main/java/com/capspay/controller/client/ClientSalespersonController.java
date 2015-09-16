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
 * Client Salesperson Controller
 * @author svangara
 *
 */

@RestController
public class ClientSalespersonController {
	private static final Logger logger = LoggerFactory.getLogger(ClientSalespersonController.class);
	
	/**
	 * get all Client Salesperson list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientSalespersonController/getClientSalespersonList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getClientSalespersonList(@RequestParam Long clientId) {
		try {
			logger.info("ClientSalespersonController -> getClientSalespersonList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Salesperson
	 * 
	 */
	@RequestMapping(value = "/clientSalespersonController/saveOrUpdateClientSalesperson", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientSalesperson(@RequestBody Object object) {
		try {
			logger.info("ClientSalespersonController -> saveOrUpdateClientSalesperson");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
