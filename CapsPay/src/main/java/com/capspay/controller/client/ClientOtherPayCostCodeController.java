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
 * Client Other Pay CostCode Controller
 * @author svangara
 *
 */

@RestController
public class ClientOtherPayCostCodeController {
	private static final Logger logger = LoggerFactory.getLogger(ClientOtherPayCostCodeController.class);
	
	/**
	 * get all Client Other Pay CostCode list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientOtherPayCostCodeController/getClientOtherPayCostCodeList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getClientOtherPayCostCodeList(@RequestParam Long clientId, @RequestParam Long contractId) {
		try {
			logger.info("ClientOtherPayCostCodeController -> getClientOtherPayCostCodeList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Other Pay CostCode
	 * 
	 */
	@RequestMapping(value = "/clientOtherPayCostCodeController/saveOrUpdateClientOtherPayCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientOtherPayCostCode(@RequestBody Object object) {
		try {
			logger.info("ClientOtherPayCostCodeController -> saveOrUpdateClientOtherPayCostCode");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
