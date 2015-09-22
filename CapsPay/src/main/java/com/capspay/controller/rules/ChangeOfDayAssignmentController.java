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
 * Change Of Day Assignment Controller
 * @author svangara
 *
 */

@RestController
public class ChangeOfDayAssignmentController {
	private static final Logger logger = LoggerFactory.getLogger(ChangeOfDayAssignmentController.class);
	
	/**
	 * get all Change Of Day Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/changeOfDayAssignmentController/getChangeOfDayAssignmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getChangeOfDayAssignmentList() {
		try {
			logger.info("ChangeOfDayAssignmentController -> getChangeOfDayAssignmentList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Change Of Day Assignment
	 * 
	 */
	@RequestMapping(value = "/changeOfDayAssignmentController/saveOrUpdateChangeOfDayAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateChangeOfDayAssignment(@RequestBody Object object) {
		try {
			logger.info("ChangeOfDayAssignmentController -> saveOrUpdateChangeOfDayAssignment");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
