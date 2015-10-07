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

import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;
import com.capspay.service.setup.ContractUnionService;



/**
 * Contract Union Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionController.class);
	
	@Autowired
	ContractUnionService contractUnionService;
	/**
	 * get all Contract Union list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/contractUnionController/getContractUnionList", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractUnionDto> getContractUnionList(final Long contractId) {
		logger.info("ContractUnionController -> getContractUnionList");
		List<ContractUnionDto> contractUnionDtoList = new ArrayList<ContractUnionDto>();
		try {
			contractUnionDtoList = contractUnionService.getContractUnionList(contractId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union
	 * 
	 */
	@RequestMapping(value = "/contractUnionController/saveOrUpdateContractUnion", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionDto saveOrUpdateContractUnion(@RequestBody ContractUnionDto contractUnionDto) {
		logger.info("ContractUnionController -> saveOrUpdateContractUnion");
		try {
			contractUnionDto = contractUnionService.saveOrUpdateContractUnion(contractUnionDto);
			if (contractUnionDto.getUpdateCount() == -1) {
				// Message if record already exists
				contractUnionDto.setMessage("The union already exists in the contract - can not add.");
			} else if (contractUnionDto.getUpdateCount() == -2) {
				// Message if contract union is in use
				contractUnionDto.setMessage("Can not delete-union it is assigned to some employee.");
			} else if (contractUnionDto.getUpdateCount() == -3) {
				// Message for concurrency control
				contractUnionDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				contractUnionDto.setMessage("");
			}
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionDto;
	}
	
	/**
	 * 
	 * @param contractId
	 * @return
	 */
	
	@RequestMapping(value = "/contractUnionController/getMissingContractUnionComboListByContractId", method = RequestMethod.GET)
	public @ResponseBody
	List<Object[]> getMissingContractUnionComboListByContractId(final Long contractId) {
		logger.info("ContractUnionController -> getMissingContractUnionComboListByContractId");
		List<Object[]> missingContractUnionComboList = new ArrayList<Object[]>();
		try {
			missingContractUnionComboList = contractUnionService.getMissingContractUnionComboListByContractId(contractId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return missingContractUnionComboList;
	}
	
	@RequestMapping(value = "/contractUnionController/copyUnion", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	void copyUnion(Long contractId,Long unionLocalId,Long contractIdTo,Long unionLocalIdTo,Long updateUser){
		logger.info("ContractUnionController -> copyUnion");
		contractUnionService.copyUnion(contractId, unionLocalId, contractIdTo, unionLocalIdTo, updateUser);
	}
	
	@RequestMapping(value = "/contractUnionController/getContractUnionComboListByContractId", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractUnionComboDto> getContractUnionComboListByContractId(final Long contractId) {
		logger.info("contractUnionController -> getContractUnionComboListByContractId");
		List<ContractUnionComboDto> contractUnionComboListByContractId = new ArrayList<ContractUnionComboDto>();
		try {
			contractUnionComboListByContractId = this.contractUnionService.getContractUnionComboListByContractId(contractId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionComboListByContractId;
	}

	public void setContractUnionService(ContractUnionService contractUnionService) {
		this.contractUnionService = contractUnionService;
	}
	
}
