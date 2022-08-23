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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.BenefitGroupComboDto;
import com.capspay.dto.setup.BenefitGroupDto;
import com.capspay.service.setup.BenefitGroupService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class BenefitGroupController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(BenefitGroupController.class);

	@Autowired
	private BenefitGroupService benefitGroupService;

	@RequestMapping(value = "/benefitGroupController/getBenefitGroupList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<BenefitGroupDto> getBenefitGroupList() throws Exception {
		logger.info("BenefitGroupController -> getBenefitGroupList");
		List<BenefitGroupDto> benefitGroupDtos = benefitGroupService.getBenefitGroupList();
		return benefitGroupDtos;
	}

	@RequestMapping(value = "/benefitGroupController/saveOrUpdateBenefitGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BenefitGroupDto saveOrUpdateBenefitGroup(@RequestBody BenefitGroupDto benefitGroupDto) throws Exception {
		logger.info("BenefitGroupController -> saveOrUpdateBenefitGroup");
		benefitGroupDto = encodeClass(BenefitGroupDto.class, benefitGroupDto);
		benefitGroupDto = this.benefitGroupService.saveOrUpdateBenefitGroup(benefitGroupDto);
		benefitGroupDto.setSuccess(true);
		return benefitGroupDto;
	}

	@RequestMapping(value = "/benefitGroupController/getBenefitGroupComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BenefitGroupComboDto> getBenefitGroupComboList(String filterParam) throws Exception {
		logger.info("BenefitGroupController -> getBenefitGroupComboList");
		filterParam = escapeHtml(filterParam);
		List<BenefitGroupComboDto> benefitGroupComboDtoList = this.benefitGroupService.getBenefitGroupComboList(filterParam);
		return benefitGroupComboDtoList;
	}

	public void setBenefitGroupService(BenefitGroupService benefitGroupService) {
		this.benefitGroupService = benefitGroupService;
	}

}
