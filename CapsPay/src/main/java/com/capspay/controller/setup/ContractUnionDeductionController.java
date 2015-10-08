package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.setup.ContractUnionDeductionDto;
import com.capspay.service.setup.ContractUnionDeductionService;



/**
 * Contract Union Deduction Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionDeductionController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionDeductionController.class);
	
	@Autowired
	private ContractUnionDeductionService contractUnionDeductionService;
	/**
	 * get all Contract Union Deduction list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/contractUnionDeductionController/getContractUnionDeductionList", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractUnionDeductionDto> getContractUnionDeductionList(Long contractUnionId) {
		List<ContractUnionDeductionDto> contractUnionDeductionList = null;
		try {
			logger.info("ContractUnionDeductionController -> getContractUnionDeductionList");
			contractUnionDeductionList = contractUnionDeductionService.getContractUnionDeductionList(contractUnionId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionDeductionList;
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union Deduction
	 * 
	 */
	@RequestMapping(value = "/contractUnionDeductionController/saveOrUpdateContractUnionDeduction", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionDeductionDto saveOrUpdateContractUnionDeduction(@RequestBody ContractUnionDeductionDto contractUnionDeductionDto) {
		try {
			logger.info("ContractUnionDeductionController -> saveOrUpdateContractUnionDeduction");
			contractUnionDeductionDto = this.contractUnionDeductionService.saveOrUpdateContractUnionDeduction(contractUnionDeductionDto);
			return contractUnionDeductionDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionDeductionDto;
	}

	public void setContractUnionDeductionService(ContractUnionDeductionService contractUnionDeductionService) {
		this.contractUnionDeductionService = contractUnionDeductionService;
	}
	
}
