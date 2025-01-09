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
import com.capspay.dto.setup.ContractWorkLocationDto;
import com.capspay.service.setup.ContractWorkLocationService;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class ContractWorkLocationController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ContractWorkLocationController.class);

	@Autowired
	private ContractWorkLocationService contractWorkLocationService;

	@RequestMapping(value = "/contractWorkLocationController/getContractWorkLocationList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ContractWorkLocationDto> getContractWorkLocationList(Integer contractId, Integer isAddAllLocations, Integer updateUser) throws Exception {
		logger.info("ContractWorkLocationController -> getContractWorkLocationList");
		List<ContractWorkLocationDto> contractWorkLocationList = new ArrayList<ContractWorkLocationDto>();
		try {
			contractWorkLocationList = contractWorkLocationService.getContractWorkLocationList(contractId, isAddAllLocations, updateUser);
			return contractWorkLocationList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/contractWorkLocationController/saveOrUpdateContractWorkLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractWorkLocationDto saveOrUpdateClientBenefitGroup(@RequestBody ContractWorkLocationDto contractWorkLocationDto) throws Exception {
		logger.info("ContractWorkLocationController -> saveOrUpdateContractWorkLocation");
		try {
			contractWorkLocationDto = encodeClass(ContractWorkLocationDto.class, contractWorkLocationDto);
			contractWorkLocationDto = this.contractWorkLocationService.saveOrUpdateContractWorkLocation(contractWorkLocationDto);
			return contractWorkLocationDto;
		} catch (Exception e) {
			throw e;
		}
	}
	@RequestMapping(value = "contractWorkLocationController/deleteContractWorkLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String deleteContractWorkLocation(@RequestBody List<ContractWorkLocationDto> contractWorkLocationDto)throws Exception{
		logger.info("contractWorkLocationController -> deleteContractWorkLocation");
		contractWorkLocationDto = encodeClassList(new TypeReference<List<ContractWorkLocationDto>>(){}, contractWorkLocationDto);
		String deleteStatus=this.contractWorkLocationService.deleteContractWorkLocation(contractWorkLocationDto);
		return escapeHtml(deleteStatus);
	}
	
	public void setContractWorkLocationService(ContractWorkLocationService contractWorkLocationService) {
		this.contractWorkLocationService = contractWorkLocationService;
	}
}
