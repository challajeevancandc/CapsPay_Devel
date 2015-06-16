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

import com.capspay.dto.setup.ContractDto;
import com.capspay.utils.ResponseMsg;
import com.capspay.service.setup.ContractsService;

/**
 * This controller is used to perform CRUD operation on hg_contract(setup
 * contract) table.
 * 
 * @author kshahu
 *
 */

@RestController
public class ContractController {
	private static final Logger logger = LoggerFactory
			.getLogger(ContractController.class);

	@Autowired
	private ContractsService contractService;

	/**
	 * get all contracts list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/contractController/getContractsList", method = RequestMethod.GET)
	@ResponseBody
	public List<ContractDto> getContractsList(String filterOperator,
			String filterByValue, String filterByProperty) {
		logger.info("ContractController -> getContractsList");
		List<ContractDto> contractDtos = contractService.getContractsList();
		return contractDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// hg_contract(contract) table data
	@RequestMapping(value = "/contractController/saveOrUpdateContract", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody ContractDto saveOrUpdateContract(
			@ModelAttribute ContractDto contractDto) {
		// String res="";
		//ResponseMsg resMsg = new ResponseMsg();
		try {
			logger.info("ContractController -> saveOrUpdateContract");
			ContractDto contract = this.contractService
					.saveOrUpdateContract(contractDto);
			contract.setSuccess(true);
			return contract;// this.contractService.saveOrUpdateContract(contractDto);
			// res=resMsg.getJsonResponse(resMsg,ApplicationConstants.SUCCESS,ApplicationConstants.SAVE_MSG);
		} catch (Exception e) {
			return contractDto;// resMsg.getJsonResponse(resMsg,ApplicationConstants.FAILURE,e.getMessage());
		}

		// return res;
	}

	public void setContractService(ContractsService contractService) {
		this.contractService = contractService;
	}

}
