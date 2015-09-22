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
 * MP Rules Assignment Controller
 * @author svangara
 *
 */

@RestController
public class MPRulesAssignmentController {
	private static final Logger logger = LoggerFactory.getLogger(MPRulesAssignmentController.class);
	
	/**
	 * get all MP Rules Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/mpRulesAssignmentController/getMPRulesAssignmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getMPRulesAssignmentList() {
		try {
			logger.info("MPRulesAssignmentController -> getMPRulesAssignmentList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting MP Rules Assignment
	 * 
	 */
	@RequestMapping(value = "/mpRulesAssignmentController/saveOrUpdateMPRulesAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateMPRulesAssignment(@RequestBody Object object) {
		try {
			logger.info("MPRulesAssignmentController -> saveOrUpdateMPRulesAssignment");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
