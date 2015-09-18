package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * State Minimum Wage Controller
 * @author svangara
 *
 */

@RestController
public class StateMinimumWageController {
	private static final Logger logger = LoggerFactory.getLogger(StateMinimumWageController.class);
	
	/**
	 * get all State Minimum Wage list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/stateMinimumWageController/getStateMinimumWageList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getStateMinimumWageList() {
		try {
			logger.info("StateMinimumWageController -> getStateMinimumWageList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting State Minimum Wage
	 * 
	 */
	@RequestMapping(value = "/stateMinimumWageController/saveOrUpdateStateMinimumWage", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateStateMinimumWage(@RequestBody Object object) {
		try {
			logger.info("StateMinimumWageController -> saveOrUpdateStateMinimumWage");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
