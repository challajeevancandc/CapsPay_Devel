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
import com.capspay.dto.rules.ConsecDayRuleAssignmentDto;
import com.capspay.dto.rules.OTRuleAssignmentDto;
import com.capspay.service.rules.ConsecDayRuleAssignmentService;
import com.fasterxml.jackson.core.type.TypeReference;



/**
 * Consec Day Rule Assignment Controller
 * @author svangara
 *
 */

@RestController
public class ConsecDayRuleAssignmentController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayRuleAssignmentController.class);
	
	@Autowired
	ConsecDayRuleAssignmentService consecDayRuleAssignmentService;
	
	/**
	 * get all Consec Day Rule Assignment list of Rules section(admin)
	 * 
	 * @return
	 */
	@RequestMapping(value = "/consecDayRuleAssignmentController/getConsecDayRuleAssignmentList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ConsecDayRuleAssignmentDto> getConsecDayRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("ConsecDayRuleAssignmentController -> getConsecDayRuleAssignmentList");
		return this.consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId);
	}
	
	/**
	 * For adding/Updating/Deleting Consec Day Rule Assignment
	 * 
	 */
	@RequestMapping(value = "/consecDayRuleAssignmentController/saveOrUpdateConsecDayRuleAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ConsecDayRuleAssignmentDto saveOrUpdateConsecDayRuleAssignment(@RequestBody ConsecDayRuleAssignmentDto consecDayRuleAssignmentDto) throws Exception {
		logger.info("ConsecDayRuleAssignmentController -> saveOrUpdateConsecDayRuleAssignment");
		consecDayRuleAssignmentDto = encodeClass(ConsecDayRuleAssignmentDto.class, consecDayRuleAssignmentDto);
		return this.consecDayRuleAssignmentService.saveOrUpdateConsecDayRuleAssignment(consecDayRuleAssignmentDto);
	}
	@RequestMapping(value = "consecDayRuleAssignmentController/deleteConsecRuleAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String deleteConsecRuleAssignment(@RequestBody List<ConsecDayRuleAssignmentDto> consecDayRuleAssignmentDto)throws Exception{
		logger.info("consecDayRuleAssignmentController -> deleteConsecRuleAssignment");
		consecDayRuleAssignmentDto = encodeClassList(new TypeReference<List<ConsecDayRuleAssignmentDto>>(){}, consecDayRuleAssignmentDto);
		String deleteStatus=this.consecDayRuleAssignmentService.deleteConsecRuleAssignment(consecDayRuleAssignmentDto);
		return escapeHtml(deleteStatus);
		
	}
}
