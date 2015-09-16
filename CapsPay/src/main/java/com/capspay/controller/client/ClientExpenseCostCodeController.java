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
 * Client Expense CostCode Controller
 * @author svangara
 *
 */

@RestController
public class ClientExpenseCostCodeController {
	private static final Logger logger = LoggerFactory.getLogger(ClientExpenseCostCodeController.class);
	
	/**
	 * get all Client Expense CostCode list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientExpenseCostCodeController/getClientExpenseCostCodeList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getClientExpenseCostCodeList(@RequestParam Long clientId, @RequestParam Long contractId) {
		try {
			logger.info("ClientExpenseCostCodeController -> getClientExpenseCostCodeList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Expense CostCode
	 * 
	 */
	@RequestMapping(value = "/clientExpenseCostCodeController/saveOrUpdateClientExpenseCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientExpenseCostCode(@RequestBody Object object) {
		try {
			logger.info("ClientExpenseCostCodeController -> saveOrUpdateClientExpenseCostCode");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
