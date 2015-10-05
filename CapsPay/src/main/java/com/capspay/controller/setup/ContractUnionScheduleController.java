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

import com.capspay.dto.combo.ContractUnionScheduleComboDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;
import com.capspay.service.setup.ContractUnionScheduleService;



/**
 * Contract Union Schedule Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionScheduleController {
	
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
	List<ContractUnionScheduleDto> getContractUnionScheduleList(final Long contractUnionId) {
		logger.info("ContractUnionScheduleController -> getContractUnionScheduleList");
		List<ContractUnionScheduleDto> contractUnionScheduleDtoList = new ArrayList<ContractUnionScheduleDto>();
		try {
				contractUnionScheduleDtoList = contractUnionScheduleService.getContractUnionScheduleList(contractUnionId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionScheduleDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union Schedule
	 * 
	 */
	@RequestMapping(value = "/contractUnionScheduleController/saveOrUpdateContractUnionSchedule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionScheduleDto saveOrUpdateContractUnionSchedule(@RequestBody ContractUnionScheduleDto contractUnionScheduleDto) {
		try {
			logger.info("ContractUnionScheduleController -> saveOrUpdateContractUnionSchedule");
			contractUnionScheduleDto = contractUnionScheduleService.saveOrUpdateContractUnionSchedule(contractUnionScheduleDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionScheduleDto;
	}
	
	@RequestMapping(value = "/contractUnionScheduleController/getContractUnionScheduleComboListByUnionId", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractUnionScheduleComboDto> getContractUnionScheduleComboListByUnionId(Long contractUnionId) {
		logger.info("contractUnionScheduleController -> getContractUnionScheduleComboListByUnionId");
		List<ContractUnionScheduleComboDto> contractUnionScheduleComboListByUnionId = new ArrayList<ContractUnionScheduleComboDto>();
		try {
			contractUnionScheduleComboListByUnionId = this.contractUnionScheduleService.getContractUnionScheduleComboListByUnionId(contractUnionId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionScheduleComboListByUnionId;
	}

	public void setContractUnionScheduleService(ContractUnionScheduleService contractUnionScheduleService) {
		this.contractUnionScheduleService = contractUnionScheduleService;
	}
	
}
