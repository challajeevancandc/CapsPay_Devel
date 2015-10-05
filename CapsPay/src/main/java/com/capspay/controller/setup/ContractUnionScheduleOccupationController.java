package com.capspay.controller.setup;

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

import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;



/**
 * Contract Union Schedule Occupation  Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionScheduleOccupationController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationController.class);
	
	@Autowired
	ContractUnionScheduleOccupationService contractUnionScheduleOccupationService;
	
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
	
	@RequestMapping(value = "/contractUnionScheduleOccupationController/getContractUnionScheduleOccupationComboListByScheduleId", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(Long contractUnionScheduleId) {
		logger.info("contractUnionScheduleController -> getContractUnionScheduleOccupationComboListByScheduleId");
		List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = new ArrayList<ContractUnionScheduleOccupationComboDto>();
		try {
			contractUnionScheduleOccupationComboList = this.contractUnionScheduleOccupationService.getContractUnionScheduleOccupationComboListByScheduleId(contractUnionScheduleId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionScheduleOccupationComboList;
	}

	public void setContractUnionScheduleOccupationService(ContractUnionScheduleOccupationService contractUnionScheduleOccupationService) {
		this.contractUnionScheduleOccupationService = contractUnionScheduleOccupationService;
	}
	
}
