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

import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.service.setup.ContractHireLocationService;

@RestController
public class ContractHireLocationController {

	private static final Logger logger = LoggerFactory.getLogger(ContractHireLocationController.class);

	@Autowired
	private ContractHireLocationService contractHireLocationService;

	/**
	 * get all contract hire location list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/contractHireLocationController/getContractHireLocationsList", method = RequestMethod.GET)
	@ResponseBody
	public List<ContractHireLocationDto> getContractHireLocationsList(@RequestParam Long contractId) {
		logger.info("ContractHireLocationController -> getContractHireLocationsList");
		List<ContractHireLocationDto> contractHireLocationList = new ArrayList<ContractHireLocationDto>();
		try {
			contractHireLocationList = contractHireLocationService.getContractHireLocationsList(contractId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractHireLocationList;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// hg_contract_hire_location(contract hire location) table data
	@RequestMapping(value = "/contractHireLocationController/saveOrUpdateContractHireLocation",  method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractHireLocationDto saveOrUpdateClientBenefitGroup(@RequestBody ContractHireLocationDto contractHireLocationDto) {
		try {
			logger.info("ContractHireLocationController -> saveOrUpdateContractHireLocation");
			contractHireLocationDto = this.contractHireLocationService.saveOrUpdateContractHireLocation(contractHireLocationDto);
			return contractHireLocationDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractHireLocationDto;
	}

	public void setContractHireLocationService(ContractHireLocationService contractHireLocationService) {
		this.contractHireLocationService = contractHireLocationService;
	}
}
