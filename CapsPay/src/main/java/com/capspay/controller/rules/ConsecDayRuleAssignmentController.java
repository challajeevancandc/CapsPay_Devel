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
 * Consec Day Rule Assignment Controller
 * @author svangara
 *
 */

@RestController
public class ConsecDayRuleAssignmentController {
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayRuleAssignmentController.class);
	
	/**
	 * get all Consec Day Rule Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/consecDayRuleAssignmentController/getConsecDayRuleAssignmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getConsecDayRuleAssignmentList() {
		try {
			logger.info("ConsecDayRuleAssignmentController -> getConsecDayRuleAssignmentList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Consec Day Rule Assignment
	 * 
	 */
	@RequestMapping(value = "/consecDayRuleAssignmentController/saveOrUpdateConsecDayRuleAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateConsecDayRuleAssignment(@RequestBody Object object) {
		try {
			logger.info("ConsecDayRuleAssignmentController -> saveOrUpdateConsecDayRuleAssignment");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
