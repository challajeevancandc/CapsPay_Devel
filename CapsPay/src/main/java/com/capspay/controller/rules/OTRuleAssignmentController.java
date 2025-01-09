package com.capspay.controller.rules;

import java.util.ArrayList;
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
import com.capspay.dto.rules.OTRuleAssignmentDto;
import com.capspay.service.rules.OTRuleAssignmentService;
import com.fasterxml.jackson.core.type.TypeReference;

/**
 * @author apuppala
 *
 */
@RestController
public class OTRuleAssignmentController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(OTRuleAssignmentController.class);
	
	@Autowired
	OTRuleAssignmentService otRuleAssignmentService;
	
	/**
	 * @return OTRuleAssignmentDto
	 * @throws Exception
	 */
	@RequestMapping(value = "/otRuleAssignmentController/getOTRuleAssignmentList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<OTRuleAssignmentDto> getOTRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("OTRuleAssignmentController -> getOTRuleAssignmentList");
		List<OTRuleAssignmentDto> otRuleAssignmentDtoList = new ArrayList<OTRuleAssignmentDto>(); 
		otRuleAssignmentDtoList = this.otRuleAssignmentService.getOTRuleAssignmentList(contractId);
		return otRuleAssignmentDtoList;
	}
	
	@RequestMapping(value = "/otRuleAssignmentController/saveOrUpdateOTRuleAssignment", method = RequestMethod.POST,headers = "Accept=application/json")
	@ResponseBody
	public OTRuleAssignmentDto saveOrUpdateOTRuleAssignment(@RequestBody OTRuleAssignmentDto otRuleAssignmentDto) throws Exception {
		logger.info("OTRuleAssignmentController -> saveOrUpdateOTRuleAssignment");
		otRuleAssignmentDto = encodeClass(OTRuleAssignmentDto.class, otRuleAssignmentDto);
		otRuleAssignmentDto = this.otRuleAssignmentService.saveOrUpdateOTRuleAssignment(otRuleAssignmentDto);
		return otRuleAssignmentDto;
	}
	@RequestMapping(value = "otRuleAssignmentController/deleteOTRuleAssignment", method = RequestMethod.POST,headers = "Accept=application/json")
	@ResponseBody
	public String deleteOTRuleAssignment(@RequestBody List<OTRuleAssignmentDto> otRuleAssignmentDto)throws Exception{
		logger.info("OTRuleAssignmentController -> deleteOTRuleAssignment");
		otRuleAssignmentDto = encodeClassList(new TypeReference<List<OTRuleAssignmentDto>>(){}, otRuleAssignmentDto);
		String deleteStatus=this.otRuleAssignmentService.deleteOTRuleAssignment(otRuleAssignmentDto);
		return escapeHtml(deleteStatus);
		
	}
}
