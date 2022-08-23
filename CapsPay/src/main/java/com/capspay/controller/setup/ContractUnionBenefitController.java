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
import com.capspay.dto.setup.ContractUnionBenefitDto;
import com.capspay.service.setup.ContractUnionBenefitService;

/**
 * 
 * @author svangara
 * 
 */
@RestController
public class ContractUnionBenefitController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionBenefitController.class);

	@Autowired
	private ContractUnionBenefitService contractUnionBenefitService;

	@RequestMapping(value = "/contractUnionBenefitController/getContractUnionBenefitList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractUnionBenefitDto> getContractUnionBenefitList(final Integer contractUnionId) throws Exception {
		logger.info("ContractUnionBenefitController -> getContractUnionBenefitList");
		List<ContractUnionBenefitDto> contractUnionBenefitDto = new ArrayList<ContractUnionBenefitDto>();
		contractUnionBenefitDto = contractUnionBenefitService.getContractUnionBenefitList(contractUnionId);
		return contractUnionBenefitDto;
	}

	@RequestMapping(value = "/contractUnionBenefitController/saveOrUpdateContractUnionBenefit", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionBenefitDto saveOrUpdateContractUnionBenefit(@RequestBody ContractUnionBenefitDto contractUnionBenefitDto) throws Exception {
		logger.info("ContractUnionBenefitController -> saveOrUpdateContractUnionBenefit" + contractUnionBenefitDto.getXmlContractTypeName());
		contractUnionBenefitDto = encodeClass(ContractUnionBenefitDto.class, contractUnionBenefitDto);
		contractUnionBenefitDto = this.contractUnionBenefitService.saveOrUpdateContractUnionBenefit(contractUnionBenefitDto);
		return contractUnionBenefitDto;
	}

	public void setContractUnionBenefitService(ContractUnionBenefitService contractUnionBenefitService) {
		this.contractUnionBenefitService = contractUnionBenefitService;
	}

}
