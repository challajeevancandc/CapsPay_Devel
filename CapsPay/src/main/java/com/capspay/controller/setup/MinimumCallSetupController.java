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
 * Minimum Call Setup Controller
 * @author svangara
 *
 */

@RestController
public class MinimumCallSetupController {
	private static final Logger logger = LoggerFactory.getLogger(MinimumCallSetupController.class);
	
	/**
	 * get all Minimum Call Setup list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/minimumCallSetupController/getMinimumCallSetupList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getMinimumCallSetupList() {
		try {
			logger.info("MinimumCallSetupController -> getMinimumCallSetupList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Minimum Call Setup
	 * 
	 */
	@RequestMapping(value = "/minimumCallSetupController/saveOrUpdateMinimumCallSetup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateMinimumCallSetup(@RequestBody Object object) {
		try {
			logger.info("MinimumCallSetupController -> saveOrUpdateMinimumCallSetup");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
