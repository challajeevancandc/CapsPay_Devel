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
import com.capspay.dto.rules.FringeRuleAssignmentDto;
import com.capspay.service.rules.FringeRuleAssignmentService;



/**
 * Fringe Rule Assignment Controller
 * @author svangara
 *
 */

@RestController
public class FringeRuleAssignmentController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(FringeRuleAssignmentController.class);
	
	@Autowired
	private FringeRuleAssignmentService fringeRuleAssignmentService;
	
	/**
	 * get all Fringe Rule Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/fringeRuleAssignmentController/getFringeRuleAssignmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<FringeRuleAssignmentDto> getFringeRuleAssignmentList(Long contractId) throws Exception{
		List<FringeRuleAssignmentDto> fringeRuleAssignmentDtos=new ArrayList<FringeRuleAssignmentDto>();
		try {
			logger.info("FringeRuleAssignmentController -> getFringeRuleAssignmentList");
		    fringeRuleAssignmentDtos = fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId);

		} catch (Exception e) {
			e.printStackTrace();
		}
		return fringeRuleAssignmentDtos;
	}
	
	/**
	 * For adding/Updating/Deleting Fringe Rule Assignment
	 * 
	 */
	@RequestMapping(value = "/fringeRuleAssignmentController/saveOrUpdateFringeRuleAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FringeRuleAssignmentDto saveOrUpdateFringeRuleAssignment(@RequestBody FringeRuleAssignmentDto fringeRuleAssignmentDto) throws Exception {
		logger.info("FringeRuleAssignmentController -> saveOrUpdateFringeRuleAssignment");
		try {
			fringeRuleAssignmentDto = this.fringeRuleAssignmentService.saveOrUpdateFringeRuleAssignment(fringeRuleAssignmentDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return fringeRuleAssignmentDto;
	}
}
