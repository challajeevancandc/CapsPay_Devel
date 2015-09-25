package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.setup.ContractWorkLocationDto;
import com.capspay.service.setup.ContractWorkLocationService;

@RestController
public class ContractWorkLocationController {

	private static final Logger logger = LoggerFactory.getLogger(ContractWorkLocationController.class);

	@Autowired
	private ContractWorkLocationService contractWorkLocationService;

	/**
	 * get all contract work location list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/contractWorkLocationController/getContractWorkLocationList", method = RequestMethod.GET)
	@ResponseBody
	public List<ContractWorkLocationDto> getContractWorkLocationList(@RequestParam Long contractId) {
		logger.info("ContractWorkLocationController -> getContractWorkLocationList");
		List<ContractWorkLocationDto> contractWorkLocationList = new ArrayList<ContractWorkLocationDto>();
		try {
			contractWorkLocationList = contractWorkLocationService.getContractWorkLocationList(contractId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractWorkLocationList;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// hg_contract_work_location(contract work location) table data
	@RequestMapping(value = "/contractWorkLocationController/saveOrUpdateContractWorkLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractWorkLocationDto saveOrUpdateClientBenefitGroup(@RequestBody ContractWorkLocationDto contractWorkLocationDto) {
		try {
			logger.info("ContractWorkLocationController -> saveOrUpdateContractWorkLocation");
			contractWorkLocationDto = this.contractWorkLocationService.saveOrUpdateContractWorkLocation(contractWorkLocationDto);
			return contractWorkLocationDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractWorkLocationDto;
	}

	public void setContractWorkLocationService(ContractWorkLocationService contractWorkLocationService) {
		this.contractWorkLocationService = contractWorkLocationService;
	}
}
