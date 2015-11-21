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
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.service.setup.ContractsService;

/**
 * This controller is used to perform CRUD operation on hg_contract(setup
 * contract) table.
 * 
 * @author kshahu
 * 
 */

@RestController
public class ContractController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractController.class);

	@Autowired
	private ContractsService contractService;

	/**
	 * get all contracts list of setup section
	 * 
	 * @return
	 */

	/*
	 * @RequestMapping(value = "/contractController/getContractsList", method =
	 * RequestMethod.GET) public @ResponseBody ResponseList<List<ContractDto>>
	 * getContractList(
	 * 
	 * @RequestParam Integer page, @RequestParam Integer startIndex,
	 * 
	 * @RequestParam Integer pageSize, String sortColumn, String sortDirection,
	 * String filter) throws Exception { try {
	 * 
	 * List<ContractDto> contractDtos = contractService.getContractsList( page,
	 * startIndex, pageSize, sortColumn, sortDirection, filter);
	 * 
	 * Long total = contractService.getTotalContracts(filter);
	 * 
	 * ResponseList<List<ContractDto>> response = new
	 * ResponseList<List<ContractDto>>( contractDtos, total, true);
	 * 
	 * return response; // return ResponseList.mapOK(contractDtos, total);
	 * 
	 * } catch (Exception e) { return new ResponseList<List<ContractDto>>(null,
	 * 0L, false); } }
	 */

	@RequestMapping(value = "/contractController/getContractsList", method = RequestMethod.GET)
	@ResponseBody
	public List<ContractDto> getContractsList() throws Exception {
		logger.info("ContractController -> getContractsList");
		List<ContractDto> contractDtos = new ArrayList<ContractDto>();
		contractDtos = contractService.getContractsList();
		return contractDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// hg_contract(contract) table data
	@RequestMapping(value = "/contractController/saveOrUpdateContract", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractDto saveOrUpdateContract(@RequestBody ContractDto contractDto) throws Exception {
		logger.info("ContractController -> saveOrUpdateContract");
		try {
			contractDto = this.contractService.saveOrUpdateContract(contractDto);
			if (contractDto.getUpdateCount() == -1) {
				contractDto.setMessage("The contract already exists in the contract list - can not add.");
			} else if (contractDto.getUpdateCount() == -2) {
				contractDto.setMessage("Can not delete contract- it is assigned to some employee.");
			} else if (contractDto.getUpdateCount() == -3) {
				contractDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				contractDto.setMessage("");
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractDto;
	}
	
	/**
	 * this return all Contract names Combo list
	 * 
	 * @author kshahu
	 * @return
	 */
	@RequestMapping(value = "/contractController/getContractComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractComboDto> getContractComboList(String filterByParam, String orderByParam1, String orderByParam2) throws Exception {
		List<ContractComboDto> contractComboDtoList = null;
		try {
			logger.info("ContractController -> getContractComboList");
			contractComboDtoList = this.contractService.getContractComboList(filterByParam, orderByParam1, orderByParam2);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractComboDtoList;
	}
	
	@RequestMapping(value = "/contractController/getContractComboListForClient", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractComboDto> getContractComboListForClient(Long clientId, String contractType, Long projectId) throws Exception {
		List<ContractComboDto> contractComboDtoList = null;
		try {
			logger.info("ContractController -> getContractComboListForClient");
			contractComboDtoList = this.contractService.getContractComboListForClient(clientId, contractType, projectId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractComboDtoList;
	}

	public void setContractService(ContractsService contractService) {
		this.contractService = contractService;
	}

}
