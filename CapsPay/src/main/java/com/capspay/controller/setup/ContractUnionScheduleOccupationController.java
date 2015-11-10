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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationSearchDto;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;



/**
 * Contract Union Schedule Occupation  Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionScheduleOccupationController extends ErrorHandlingController {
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
	List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Long contractUnionScheduleId, final int isActive) throws Exception {
		logger.info("ContractUnionScheduleOccupationController -> getContractUnionScheduleOccupationList");
		List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationDtos = new ArrayList<ContractUnionScheduleOccupationDto>();
		try {
			contractUnionScheduleOccupationDtos = contractUnionScheduleOccupationService.getContractUnionScheduleOccupationList(contractUnionScheduleId, isActive);
			return contractUnionScheduleOccupationDtos;
		} catch (Exception e) {
			throw e;
		}
		
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union Schedule Occupation 
	 * 
	 */
	@RequestMapping(value = "/contractUnionScheduleOccupationController/saveOrUpdateContractUnionScheduleOccupation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionScheduleOccupationDto saveOrUpdateContractUnionScheduleOccupation(@RequestBody ContractUnionScheduleOccupationDto contractUnionScheduleOccupationDto) throws Exception {
		try {
			logger.info("ContractUnionScheduleOccupationController -> saveOrUpdateContractUnionScheduleOccupation");
			contractUnionScheduleOccupationDto = contractUnionScheduleOccupationService.saveOrUpdateContractUnionScheduleOccupation(contractUnionScheduleOccupationDto);
			return contractUnionScheduleOccupationDto;
		} catch (Exception e) {
			throw e;
		}
		
	}
	
	@RequestMapping(value = "/contractUnionScheduleOccupationController/getContractUnionScheduleOccupationComboListByScheduleId", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(Long contractUnionScheduleId) throws Exception {
		logger.info("contractUnionScheduleController -> getContractUnionScheduleOccupationComboListByScheduleId");
		List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = new ArrayList<ContractUnionScheduleOccupationComboDto>();
		try {
			contractUnionScheduleOccupationComboList = this.contractUnionScheduleOccupationService.getContractUnionScheduleOccupationComboListByScheduleId(contractUnionScheduleId);
			return contractUnionScheduleOccupationComboList;
		} catch (Exception e) {
			throw e;
		}
		
	}

	@RequestMapping(value = "/contractUnionScheduleOccupationController/getContractUnionScheduleOccupationListByColumns", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractUnionScheduleOccupationSearchDto> getContractUnionScheduleOccupationListByColumns(String occupationCode, String description) throws Exception {
		logger.info("ContractUnionScheduleOccupationController -> getContractUnionScheduleOccupationListByColumns");
		List<ContractUnionScheduleOccupationSearchDto> contractUnionScheduleOccupationListByColumns = new ArrayList<ContractUnionScheduleOccupationSearchDto>();
		try {
			contractUnionScheduleOccupationListByColumns = contractUnionScheduleOccupationService.getContractUnionScheduleOccupationListByColumns(occupationCode, description);
			return contractUnionScheduleOccupationListByColumns;
		} catch (Exception e) {
			throw e;
		}
		
	}
	
	public void setContractUnionScheduleOccupationService(ContractUnionScheduleOccupationService contractUnionScheduleOccupationService) {
		this.contractUnionScheduleOccupationService = contractUnionScheduleOccupationService;
	}
	
}
