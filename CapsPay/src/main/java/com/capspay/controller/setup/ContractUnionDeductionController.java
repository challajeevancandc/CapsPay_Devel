package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Contract Union Deduction Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionDeductionController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionDeductionController.class);
	
	/**
	 * get all Contract Union Deduction list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/contractUnionDeductionController/getContractUnionDeductionList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getContractUnionDeductionList(Long contractId, Long contractUnionId) {
		try {
			logger.info("ContractUnionDeductionController -> getContractUnionDeductionList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union Deduction
	 * 
	 */
	@RequestMapping(value = "/contractUnionDeductionController/saveOrUpdateContractUnionDeduction", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateContractUnionDeduction(@RequestBody Object object) {
		try {
			logger.info("ContractUnionDeductionController -> saveOrUpdateContractUnionDeduction");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
