package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Client Billing Pool Controller
 * @author svangara
 *
 */

@RestController
public class ClientBillingPoolController {
	private static final Logger logger = LoggerFactory.getLogger(ClientBillingPoolController.class);
	
	/**
	 * get all Client Billing Pool list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientBillingPoolController/getClientBillingPoolList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getClientBillingPoolList() {
		try {
			logger.info("ClientBillingPoolController -> getClientBillingPoolList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Billing Pool
	 * 
	 */
	@RequestMapping(value = "/clientBillingPoolController/saveOrUpdateClientBillingPool", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientBillingPool(@RequestBody Object object) {
		try {
			logger.info("ClientBillingPoolController -> saveOrUpdateClientBillingPool");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
