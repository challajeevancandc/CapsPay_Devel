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
 * Contract Union Benefit Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionBenefitController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionBenefitController.class);
	
	/**
	 * get all Contract Union Benefit list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/contractUnionBenefitController/getContractUnionBenefitList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getContractUnionBenefitList(Long contractId, Long contractUnionId) {
		try {
			logger.info("ContractUnionBenefitController -> getContractUnionBenefitList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union Benefit
	 * 
	 */
	@RequestMapping(value = "/contractUnionBenefitController/saveOrUpdateContractUnionBenefit", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateContractUnionBenefit(@RequestBody Object object) {
		try {
			logger.info("ContractUnionBenefitController -> saveOrUpdateContractUnionBenefit");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
