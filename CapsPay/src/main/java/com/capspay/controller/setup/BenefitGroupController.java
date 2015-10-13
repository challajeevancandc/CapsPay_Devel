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
 * This controller is used to perform CRUD operation on cc_benefit_group(setup
 * BenefitGroup) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class BenefitGroupController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(BenefitGroupController.class);

	@Autowired
	private BenefitGroupService benefitGroupService;

	/**
	 * get all BenefitGroup list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/benefitGroupController/getBenefitGroupList", method = RequestMethod.GET)
	@ResponseBody
	public List<BenefitGroupDto> getBenefitGroupList() throws Exception {
		logger.info("BenefitGroupController -> getBenefitGroupList");
		List<BenefitGroupDto> benefitGroupDtos = benefitGroupService.getBenefitGroupList();
		return benefitGroupDtos;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * cc_benefit_group(BenefitGroupDto) table data
	 * 
	 */
	@RequestMapping(value = "/benefitGroupController/saveOrUpdateBenefitGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BenefitGroupDto saveOrUpdateBenefitGroup(@RequestBody BenefitGroupDto benefitGroupDto) throws Exception {
			logger.info("BenefitGroupController -> saveOrUpdateBenefitGroup");
			benefitGroupDto = this.benefitGroupService.saveOrUpdateBenefitGroup(benefitGroupDto);
			benefitGroupDto.setSuccess(true);
			return benefitGroupDto;
	}

	/**
	 * this return all BenefitGroup Combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/benefitGroupController/getBenefitGroupComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<BenefitGroupComboDto> getBenefitGroupComboList(String filterParam) throws Exception {
		logger.info("BenefitGroupController -> getBenefitGroupComboList");
		List<BenefitGroupComboDto> benefitGroupComboDtoList = this.benefitGroupService.getBenefitGroupComboList(filterParam);
		return benefitGroupComboDtoList;
	}

	public void setBenefitGroupService(BenefitGroupService benefitGroupService) {
		this.benefitGroupService = benefitGroupService;
	}

}
