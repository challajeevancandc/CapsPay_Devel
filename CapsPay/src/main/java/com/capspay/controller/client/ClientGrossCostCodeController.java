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
 * Client Gross CostCode Controller
 * @author svangara
 *
 */

@RestController
public class ClientGrossCostCodeController {
	private static final Logger logger = LoggerFactory.getLogger(ClientGrossCostCodeController.class);
	
	/**
	 * get all Client Gross CostCode list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientGrossCostCodeController/getClientGrossCostCodeList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getClientGrossCostCodeList(@RequestParam Long clientId) {
		try {
			logger.info("ClientGrossCostCodeController -> getClientGrossCostCodeList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Gross CostCode
	 * 
	 */
	@RequestMapping(value = "/clientGrossCostCodeController/saveOrUpdateClientGrossCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientGrossCostCode(@RequestBody Object object) {
		try {
			logger.info("ClientGrossCostCodeController -> saveOrUpdateClientGrossCostCode");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
