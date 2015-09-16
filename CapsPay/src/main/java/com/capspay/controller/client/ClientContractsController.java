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
 * Client Contracts Controller
 * @author svangara
 *
 */

@RestController
public class ClientContractsController {
	private static final Logger logger = LoggerFactory.getLogger(ClientContractsController.class);
	
	/**
	 * get all Client Contracts list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientContractsController/getClientContractsList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getClientContractsList(@RequestParam Long clientId) {
		try {
			logger.info("ClientContractsController -> getClientContractsList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Contracts
	 * 
	 */
	@RequestMapping(value = "/clientContractsController/saveOrUpdateClientContracts", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientContracts(@RequestBody Object object) {
		try {
			logger.info("ClientContractsController -> saveOrUpdateClientContracts");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
