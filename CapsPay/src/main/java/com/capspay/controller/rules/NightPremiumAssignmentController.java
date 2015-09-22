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
 * Night Premium Assignment Controller
 * @author svangara
 *
 */

@RestController
public class NightPremiumAssignmentController {
	private static final Logger logger = LoggerFactory.getLogger(NightPremiumAssignmentController.class);
	
	/**
	 * get all Night Premium Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/nightPremiumAssignmentController/getNightPremiumAssignmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getNightPremiumAssignmentList() {
		try {
			logger.info("NightPremiumAssignmentController -> getNightPremiumAssignmentList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Night Premium Assignment
	 * 
	 */
	@RequestMapping(value = "/nightPremiumAssignmentController/saveOrUpdateNightPremiumAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateNightPremiumAssignment(@RequestBody Object object) {
		try {
			logger.info("NightPremiumAssignmentController -> saveOrUpdateNightPremiumAssignment");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
