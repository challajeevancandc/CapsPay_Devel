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
 * Contract Union Schedule Occupation Scale Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionScheduleOccupationScaleController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationScaleController.class);
	
	/**
	 * get all Contract Union Schedule Occupation Scale list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/contractUnionScheduleOccupationScaleController/getContractUnionScheduleOccupationScaleList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getContractUnionScheduleOccupationScaleList(Long contractId, Long contractUnionId, Long contractUnionScheduleId, Long contractUnionScheduleOccupationId) {
		try {
			logger.info("ContractUnionScheduleOccupationScaleController -> getContractUnionScheduleOccupationScaleList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union Schedule Occupation Scale
	 * 
	 */
	@RequestMapping(value = "/contractUnionScheduleOccupationScaleController/saveOrUpdateContractUnionScheduleOccupationScale", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateContractUnionScheduleOccupationScale(@RequestBody Object object) {
		try {
			logger.info("ContractUnionScheduleOccupationScaleController -> saveOrUpdateContractUnionScheduleOccupationScale");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
