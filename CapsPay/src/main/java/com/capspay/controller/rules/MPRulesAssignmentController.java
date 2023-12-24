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
import com.capspay.dto.rules.MPRuleAssignmentDto;
import com.capspay.dto.rules.OTRuleAssignmentDto;
import com.capspay.service.rules.MPRuleAssignmentService;
import com.fasterxml.jackson.core.type.TypeReference;



/**
 * MP Rules Assignment Controller
 * @author svangara
 *
 */

@RestController
public class MPRulesAssignmentController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(MPRulesAssignmentController.class);
	
	@Autowired
	MPRuleAssignmentService mpRuleAssignmentService;
	
	/**
	 * get all MP Rules Assignment list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/mpRulesAssignmentController/getMPRuleAssignmentList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	 List<MPRuleAssignmentDto> getMPRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("MPRulesAssignmentController -> getMPRuleAssignmentList");
		return this.mpRuleAssignmentService.getMPRuleAssignmentList(contractId);
	}
	
	/**
	 * For adding/Updating/Deleting MP Rules Assignment
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/mpRulesAssignmentController/saveOrUpdateMPRuleAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	MPRuleAssignmentDto saveOrUpdateMPRuleAssignment(@RequestBody MPRuleAssignmentDto mpRuleAssignmentDto) throws Exception {
		logger.info("MPRulesAssignmentController -> saveOrUpdateMPRuleAssignment");
		mpRuleAssignmentDto = encodeClass(MPRuleAssignmentDto.class, mpRuleAssignmentDto);
		return this.mpRuleAssignmentService.saveOrUpdateMPRuleAssignment(mpRuleAssignmentDto);
	}
	
	@RequestMapping(value = "/mpRulesAssignmentController/deleteMpRuleAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public String deleteOTRuleAssignment(@RequestBody List<MPRuleAssignmentDto> mpRuleAssignmentDto)throws Exception{
		logger.info("mpRulesAssignmentController -> deleteMpRuleAssignment");
		mpRuleAssignmentDto = encodeClassList(new TypeReference<List<MPRuleAssignmentDto>>(){}, mpRuleAssignmentDto);
		String deleteStatus=this.mpRuleAssignmentService.deleteMpRuleAssignment(mpRuleAssignmentDto);
		return escapeHtml(deleteStatus);
		
	}
}
