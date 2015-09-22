package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Bank Account Controller
 * @author svangara
 *
 */

@RestController
public class BankAccountController {
	private static final Logger logger = LoggerFactory.getLogger(BankAccountController.class);
	
	/**
	 * get all Bank Account list of Eor section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/bankAccountController/getBankAccountList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getBankAccountList() {
		try {
			logger.info("BankAccountController -> getBankAccountList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Bank Account
	 * 
	 */
	@RequestMapping(value = "/bankAccountController/saveOrUpdateBankAccount", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateBankAccount(@RequestBody Object object) {
		try {
			logger.info("BankAccountController -> saveOrUpdateBankAccount");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
