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
import com.capspay.dto.combo.ContractUnionScheduleComboDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;
import com.capspay.service.setup.ContractUnionScheduleService;



/**
 * Contract Union Schedule Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionScheduleController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleController.class);
	
	@Autowired
	ContractUnionScheduleService contractUnionScheduleService;
	
	/**
	 * get all Contract Union Schedule list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/contractUnionScheduleController/getContractUnionScheduleList", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractUnionScheduleDto> getContractUnionScheduleList(final Long contractUnionId) throws Exception {
		logger.info("ContractUnionScheduleController -> getContractUnionScheduleList");
		List<ContractUnionScheduleDto> contractUnionScheduleDtoList = new ArrayList<ContractUnionScheduleDto>();
		try {
			contractUnionScheduleDtoList = contractUnionScheduleService.getContractUnionScheduleList(contractUnionId);
			return contractUnionScheduleDtoList;
		} catch (Exception e) {
			throw e;
		}
		
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union Schedule
	 * 
	 */
	@RequestMapping(value = "/contractUnionScheduleController/saveOrUpdateContractUnionSchedule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionScheduleDto saveOrUpdateContractUnionSchedule(@RequestBody ContractUnionScheduleDto contractUnionScheduleDto) throws Exception {
		try {
			logger.info("ContractUnionScheduleController -> saveOrUpdateContractUnionSchedule");
			contractUnionScheduleDto = contractUnionScheduleService.saveOrUpdateContractUnionSchedule(contractUnionScheduleDto);
			if (contractUnionScheduleDto.getUpdateCount() == -1) {
				// Message if record already exists
				contractUnionScheduleDto.setMessage("The contract union schedule already exists - can not add.");
			} else if (contractUnionScheduleDto.getUpdateCount() == -2) {
				// Message if contract union schedule is in use
				if(contractUnionScheduleDto.getMessage().equalsIgnoreCase(""))
				contractUnionScheduleDto.setMessage("Can not delete-contract union schedule it is assigned to some batch.");
			} else if (contractUnionScheduleDto.getUpdateCount() == -3) {
				// Message for concurrency control
				contractUnionScheduleDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				contractUnionScheduleDto.setMessage("");
			}
		} catch (Exception e) {
			throw e;
		}
		return contractUnionScheduleDto;
	}
	
	@RequestMapping(value = "/contractUnionScheduleController/getContractUnionScheduleComboListByUnionId", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractUnionScheduleComboDto> getContractUnionScheduleComboListByUnionId(Long contractUnionId) throws Exception {
		logger.info("contractUnionScheduleController -> getContractUnionScheduleComboListByUnionId");
		List<ContractUnionScheduleComboDto> contractUnionScheduleComboListByUnionId = new ArrayList<ContractUnionScheduleComboDto>();
		try {
			contractUnionScheduleComboListByUnionId = this.contractUnionScheduleService.getContractUnionScheduleComboListByUnionId(contractUnionId);
		} catch (Exception e) {
			throw e;
		}
		return contractUnionScheduleComboListByUnionId;
	}

	public void setContractUnionScheduleService(ContractUnionScheduleService contractUnionScheduleService) {
		this.contractUnionScheduleService = contractUnionScheduleService;
	}
	
}
