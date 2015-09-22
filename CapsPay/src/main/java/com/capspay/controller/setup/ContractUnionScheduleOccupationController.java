package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Contract Union Schedule Occupation  Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionScheduleOccupationController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationController.class);
	
	/**
	 * get all Contract Union Schedule Occupation  list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/contractUnionScheduleOccupationController/getContractUnionScheduleOccupationList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getContractUnionScheduleOccupationList(Long contractId, Long contractUnionId, Long contractUnionScheduleId, Long contractUnionScheduleOccupationId) {
		try {
			logger.info("ContractUnionScheduleOccupationController -> getContractUnionScheduleOccupationList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union Schedule Occupation 
	 * 
	 */
	@RequestMapping(value = "/contractUnionScheduleOccupationController/saveOrUpdateContractUnionScheduleOccupation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateContractUnionScheduleOccupation(@RequestBody Object object) {
		try {
			logger.info("ContractUnionScheduleOccupationController -> saveOrUpdateContractUnionScheduleOccupation");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
