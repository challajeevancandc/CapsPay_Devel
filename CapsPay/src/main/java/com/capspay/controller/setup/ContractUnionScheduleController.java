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
 * Contract Union Schedule Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionScheduleController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleController.class);
	
	/**
	 * get all Contract Union Schedule list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/contractUnionScheduleController/getContractUnionScheduleList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getContractUnionScheduleList(Long contractId, Long contractUnionId) {
		try {
			logger.info("ContractUnionScheduleController -> getContractUnionScheduleList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union Schedule
	 * 
	 */
	@RequestMapping(value = "/contractUnionScheduleController/saveOrUpdateContractUnionSchedule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateContractUnionSchedule(@RequestBody Object object) {
		try {
			logger.info("ContractUnionScheduleController -> saveOrUpdateContractUnionSchedule");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
