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
 * Rest Violation Rule Assignment Controller
 * @author svangara
 *
 */

@RestController
public class RestViolationRuleAssignmentController {
	private static final Logger logger = LoggerFactory.getLogger(RestViolationRuleAssignmentController.class);
	
	/**
	 * get all Rest Violation Rule Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/restViolationRuleAssignmentController/getRestViolationRuleAssignmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getRestViolationRuleAssignmentList() {
		try {
			logger.info("RestViolationRuleAssignmentController -> getRestViolationRuleAssignmentList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Rest Violation Rule Assignment
	 * 
	 */
	@RequestMapping(value = "/restViolationRuleAssignmentController/saveOrUpdateRestViolationRuleAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateRestViolationRuleAssignment(@RequestBody Object object) {
		try {
			logger.info("RestViolationRuleAssignmentController -> saveOrUpdateRestViolationRuleAssignment");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
