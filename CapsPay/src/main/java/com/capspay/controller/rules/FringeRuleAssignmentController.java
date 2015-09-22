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
 * Fringe Rule Assignment Controller
 * @author svangara
 *
 */

@RestController
public class FringeRuleAssignmentController {
	private static final Logger logger = LoggerFactory.getLogger(FringeRuleAssignmentController.class);
	
	/**
	 * get all Fringe Rule Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/fringeRuleAssignmentController/getFringeRuleAssignmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getFringeRuleAssignmentList() {
		try {
			logger.info("FringeRuleAssignmentController -> getFringeRuleAssignmentList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Fringe Rule Assignment
	 * 
	 */
	@RequestMapping(value = "/fringeRuleAssignmentController/saveOrUpdateFringeRuleAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateFringeRuleAssignment(@RequestBody Object object) {
		try {
			logger.info("FringeRuleAssignmentController -> saveOrUpdateFringeRuleAssignment");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
