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
import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.service.setup.ContractHireLocationService;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class ContractHireLocationController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ContractHireLocationController.class);

	@Autowired
	private ContractHireLocationService contractHireLocationService;

	@RequestMapping(value = "/contractHireLocationController/getContractHireLocationsList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ContractHireLocationDto> getContractHireLocationsList(Integer contractId, Integer isAddAllLocations, Integer updateUser) throws Exception {
		logger.info("ContractHireLocationController -> getContractHireLocationsList");
		List<ContractHireLocationDto> contractHireLocationList = new ArrayList<ContractHireLocationDto>();
		try {
			contractHireLocationList = contractHireLocationService.getContractHireLocationsList(contractId, isAddAllLocations, updateUser);
			return contractHireLocationList;
		} catch (Exception e) {
			throw e;
		}

	}

	@RequestMapping(value = "/contractHireLocationController/saveOrUpdateContractHireLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractHireLocationDto saveOrUpdateContractHireLocation(@RequestBody ContractHireLocationDto contractHireLocationDto) throws Exception {
		logger.info("ContractHireLocationController -> saveOrUpdateContractHireLocation");
		try {
			contractHireLocationDto = encodeClass(ContractHireLocationDto.class, contractHireLocationDto);
			contractHireLocationDto = this.contractHireLocationService.saveOrUpdateContractHireLocation(contractHireLocationDto);
			return contractHireLocationDto;
		} catch (Exception e) {
			throw e;
		}
	}
	@RequestMapping(value = "contractHireLocationController/deleteContractHireLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String deleteContractHireLocation(@RequestBody List<ContractHireLocationDto> contractHireLocationDto)throws Exception{
		logger.info("ContractHireLocationController -> deleteContractHireLocation");
		contractHireLocationDto = encodeClassList(new TypeReference<List<ContractHireLocationDto>>(){}, contractHireLocationDto);
		String deleteStatus=this.contractHireLocationService.deleteContractHireLocation(contractHireLocationDto);
		return escapeHtml(deleteStatus);
		
	}

	public void setContractHireLocationService(ContractHireLocationService contractHireLocationService) {
		this.contractHireLocationService = contractHireLocationService;
	}
}
