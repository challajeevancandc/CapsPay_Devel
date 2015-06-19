package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.setup.ContractWorkLocationDto;
import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.service.setup.ContractWorkLocationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.ResponseMsg;

@RestController
public class ContractWorkLocationController {

	private static final Logger logger = LoggerFactory
			.getLogger(ContractWorkLocationController.class);

	@Autowired
	private ContractWorkLocationService contractWorkLocationService;

	/**
	 * get all contract work location list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/contractWorkLocationController/getContractWorkLocationsList", method = RequestMethod.GET)
	@ResponseBody
	public List<ContractWorkLocationDto> getContractWorkLocationsList(int id,
			String filterByParam, String orderByParam) {
		logger.info("ContractWorkLocationController -> getContractWorkLocationsList");
		List<ContractWorkLocationDto> contractWorkLocationDtoList = contractWorkLocationService
				.getContractWorkLocationsList(id, filterByParam, orderByParam);
		return contractWorkLocationDtoList;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// hg_contract_work_location(contract work location) table data
	@RequestMapping(value = "/contractWorkLocationController/saveOrUpdateContractWorkLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody ContractWorkLocationDto saveOrUpdateContractWorkLocation(
			@ModelAttribute ContractWorkLocationDto contractWorkLocationDto) {
		try {
			logger.info("ContractWorkLocationController -> saveOrUpdateContractContractWorkLocation");
			contractWorkLocationDto = this.contractWorkLocationService
					.saveOrUpdateContractWorkLocation(contractWorkLocationDto);
			contractWorkLocationDto.setSuccess(true);
			return contractWorkLocationDto;
		} 
		catch (Exception e) {
			e.printStackTrace();
			return contractWorkLocationDto;
		}
	}

	public void setContractWorkLocationService(
			ContractWorkLocationService contractWorkLocationService) {
		this.contractWorkLocationService = contractWorkLocationService;
	}
}
