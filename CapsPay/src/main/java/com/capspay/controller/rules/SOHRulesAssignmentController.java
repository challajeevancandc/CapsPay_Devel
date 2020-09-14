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
import com.capspay.dto.rules.SOHRulesAssignmentDto;
import com.capspay.service.rules.SOHRulesAssignmentService;

/**
 * Rules - SOHRulesAssignment Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class SOHRulesAssignmentController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(SOHRulesAssignmentController.class);

	@Autowired
	private SOHRulesAssignmentService sohRulesServiceAssignment;
	
	/**
	 * get all SOH Rules Assignment list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */
	@RequestMapping(value = "/sohRulesAssignmentController/getSOHRuleAssignmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<SOHRulesAssignmentDto> getSOHRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("SOHRulesAssignmentController -> getSOHRuleAssignmentList");
		return this.sohRulesServiceAssignment.getSOHRuleAssignmentList(contractId);
	}
	
	/**
	 * For adding/Updating/Deleting SOH Rules Assignment
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/sohRulesAssignmentController/saveOrUpdateSOHRuleAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	SOHRulesAssignmentDto saveOrUpdateSOHRuleAssignment(@RequestBody SOHRulesAssignmentDto sohRulesAssignmentDto) throws Exception {
		logger.info("SOHRulesAssignmentController -> saveOrUpdateSOHRuleAssignment");
		sohRulesAssignmentDto = encodeClass(SOHRulesAssignmentDto.class, sohRulesAssignmentDto);
		return this.sohRulesServiceAssignment.saveOrUpdateSOHRulesAssignment(sohRulesAssignmentDto);
	}

	public void setSohRulesServiceAssignment(SOHRulesAssignmentService sohRulesServiceAssignment) {
		this.sohRulesServiceAssignment = sohRulesServiceAssignment;
	}

}