package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.rules.RestViolationRuleAssignmentDto;
import com.capspay.service.rules.RestViolationRuleAssignmentService;



/**
 * Rest Violation Rule Assignment Controller
 * @author svangara
 *
 */

@RestController
public class RestViolationRuleAssignmentController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(RestViolationRuleAssignmentController.class);
	
	@Autowired
	RestViolationRuleAssignmentService restViolationRuleAssignmentService;
	
	/**
	 * get all Rest Violation Rule Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/restViolationRuleAssignmentController/getRestViolationRuleAssignmentList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RestViolationRuleAssignmentDto> getRestViolationRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("RestViolationRuleAssignmentController -> getRestViolationRuleAssignmentList");
		return restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId);
	}
	
	/**
	 * For adding/Updating/Deleting Rest Violation Rule Assignment
	 * 
	 */
	@RequestMapping(value = "/restViolationRuleAssignmentController/saveOrUpdateRestViolationRuleAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	RestViolationRuleAssignmentDto saveOrUpdateRestViolationRuleAssignment(@RequestBody RestViolationRuleAssignmentDto restViolationRuleAssignmentDto) throws Exception {
		logger.info("RestViolationRuleAssignmentController -> saveOrUpdateRestViolationRuleAssignment");
		restViolationRuleAssignmentDto = encodeClass(RestViolationRuleAssignmentDto.class, restViolationRuleAssignmentDto);
		return this.restViolationRuleAssignmentService.saveOrUpdateRestViolationRuleAssignment(restViolationRuleAssignmentDto);
	}
}
