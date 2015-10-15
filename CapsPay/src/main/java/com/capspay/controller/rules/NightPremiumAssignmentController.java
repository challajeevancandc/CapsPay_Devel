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
import com.capspay.dto.rules.NightPremiumAssignmentDto;
import com.capspay.service.rules.NightPremiumAssignmentService;



/**
 * Night Premium Assignment Controller
 * @author svangara
 *
 */

@RestController
public class NightPremiumAssignmentController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(NightPremiumAssignmentController.class);
	
	@Autowired
	private NightPremiumAssignmentService nightPremiumAssignmentService;
	/**
	 * get all Night Premium Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/nightPremiumAssignmentController/getNightPremiumAssignmentList", method = RequestMethod.GET)
	List<NightPremiumAssignmentDto> getNightPremiumAssignmentList(Long contractId) throws Exception {
		logger.info("NightPremiumAssignmentController -> getNightPremiumAssignmentList");
		List<NightPremiumAssignmentDto> nightPremiumAssignmentDto=new ArrayList<NightPremiumAssignmentDto>();
		try {
			nightPremiumAssignmentDto = nightPremiumAssignmentService.getNightPremiumAssignmentList(contractId);
			return nightPremiumAssignmentDto;

		} catch (Exception e) {
			throw e;
		}	
	}
	
	/**
	 * For adding/Updating/Deleting Night Premium Assignment
	 * 
	 */
	@RequestMapping(value = "/nightPremiumAssignmentController/saveOrUpdateNightPremiumAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	NightPremiumAssignmentDto saveOrUpdateNightPremiumAssignment(@RequestBody NightPremiumAssignmentDto nightPremiumAssignmentDto) throws Exception {
		logger.info("NightPremiumAssignmentController -> saveOrUpdateNightPremiumAssignment");
		try {
			nightPremiumAssignmentDto = this.nightPremiumAssignmentService.saveOrUpdateNightPremiumAssignment(nightPremiumAssignmentDto);
			return nightPremiumAssignmentDto;
		} catch (Exception e) {
			throw e;
		}
	}
}
