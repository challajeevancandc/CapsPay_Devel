package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.model.setup.ContractHireLocation;
import com.capspay.service.setup.ContractHireLocationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.ResponseMsg;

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
	public List<ContractHireLocationDto> getContractHireLocationsList(Long contractId,String filterByParam, String orderByParam) {
		logger.info("ContractHireLocationController -> getContractHireLocationsList");
		List<ContractHireLocationDto> contractHireLocationList = new ArrayList<ContractHireLocationDto>();
		try {
			contractHireLocationList = contractHireLocationService.getContractHireLocationsList(contractId, filterByParam, orderByParam);
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		return contractHireLocationList;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// hg_contract_hire_location(contract hire location) table data
	@RequestMapping(value = "/contractHireLocationController/saveOrUpdateContractHireLocation", method = RequestMethod.POST)
	public @ResponseBody
	String saveOrUpdateContractHireLocation(@ModelAttribute ContractHireLocation contracthireLocation) {
		String res = "";
		ResponseMsg resMsg = new ResponseMsg();
		try {
			logger.info("ContractWorkLocationController -> saveOrUpdateContractHireLocation");
			this.contractHireLocationService.saveOrUpdateContractHireLocation(contracthireLocation);
			res = resMsg.getJsonResponse(resMsg, ApplicationConstants.SUCCESS,ApplicationConstants.SAVE_MSG);
		} catch (Exception e) {
			res = resMsg.getJsonResponse(resMsg, ApplicationConstants.FAILURE,e.getMessage());
		}

		return res;
	}

	public void setContractHireLocationService(
			ContractHireLocationService contractHireLocationService) {
		this.contractHireLocationService = contractHireLocationService;
	}
}
