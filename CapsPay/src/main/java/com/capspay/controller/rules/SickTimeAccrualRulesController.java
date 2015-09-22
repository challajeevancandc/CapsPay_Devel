package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Sick Time Accrual Rules Controller
 * @author svangara
 *
 */

@RestController
public class SickTimeAccrualRulesController {
	private static final Logger logger = LoggerFactory.getLogger(SickTimeAccrualRulesController.class);
	
	/**
	 * get all Sick Time Accrual Rules list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/sickTimeAccrualRulesController/getSickTimeAccrualRulesList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getSickTimeAccrualRulesList() {
		try {
			logger.info("SickTimeAccrualRulesController -> getSickTimeAccrualRulesList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Sick Time Accrual Rules
	 * 
	 */
	@RequestMapping(value = "/sickTimeAccrualRulesController/saveOrUpdateSickTimeAccrualRules", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateSickTimeAccrualRules(@RequestBody Object object) {
		try {
			logger.info("SickTimeAccrualRulesController -> saveOrUpdateSickTimeAccrualRules");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
