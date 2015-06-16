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

import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.service.setup.ContractWorkLocationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.ResponseMsg;

@RestController
public class ContractWorkLocationController {

private static final Logger logger = LoggerFactory.getLogger(ContractWorkLocationController.class);
	
	@Autowired
	private ContractWorkLocationService contractWorkLocationService;

	/**
	 * get all contract work location list of setup section
	 * @return
	 */
	@RequestMapping(value = "/contractWorkLocationController/getContractWorkLocationsList", method = RequestMethod.GET)
	@ResponseBody
	public List<ContractWorkLocation> getContractWorkLocationsList(String filterByParam, String orderByParam) {
		logger.info("ContractWorkLocationController -> getContractWorkLocationsList");
		List<ContractWorkLocation> contractWorkLocationList = contractWorkLocationService.getContractWorkLocationsList(filterByParam, orderByParam);
		return contractWorkLocationList;
	}

	
	//For adding/Updating/Deleting(means just update deleted column) hg_contract_work_location(contract work location) table data
	@RequestMapping(value = "/contractWorkLocationController/saveOrUpdateContractWorkLocation", method = RequestMethod.POST)
	public @ResponseBody String saveOrUpdateContractWorkLocation(@ModelAttribute ContractWorkLocation contractWorkLocation)
	{	
		String res="";
		ResponseMsg resMsg=new ResponseMsg();
		try {
			logger.info("contractWorkLocationController -> saveOrUpdateContractWorkLocation");
			this.contractWorkLocationService.saveOrUpdateContractWorkLocation(contractWorkLocation);
			res=resMsg.getJsonResponse(resMsg,ApplicationConstants.SUCCESS,ApplicationConstants.SAVE_MSG);
		} catch (Exception e) {
			res=resMsg.getJsonResponse(resMsg,ApplicationConstants.FAILURE,e.getMessage());
		}
		
		return res;
	}
	
	public void setContractWorkLocationService(ContractWorkLocationService contractWorkLocationService) {
		this.contractWorkLocationService = contractWorkLocationService;
	}
}
