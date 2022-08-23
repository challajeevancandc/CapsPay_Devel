package com.capspay.controller.rules;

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
import com.capspay.dto.combo.RestViolationRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.RestViolationRuleDetailDto;
import com.capspay.dto.rules.RestViolationRuleDto;
import com.capspay.service.rules.RestViolationRuleService;

/**
 * Rules - Rest Violation Rules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class RestViolationRuleController  extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(RestViolationRuleController.class);

	@Autowired
	private RestViolationRuleService restViolationRuleService;

	/**
	 * To get the RestViolationRules combo list for RestViolationRules page
	 * (admin's rules section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/restViolationRulesController/getRestViolationRulesComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RestViolationRuleComboDto> getRestViolationRulesComboList() throws Exception{
		logger.info("RestViolationRulesController -> getRestViolationRuleComboList");
		List<RestViolationRuleComboDto> restViolationRulesComboDtos = this.restViolationRuleService.getRestViolationRuleComboList();
		return restViolationRulesComboDtos;
	}

	@RequestMapping(value = "/restViolationRuleController/getRestViolationRuleList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RestViolationRuleDto> getRestViolationRuleList() throws Exception {
		logger.info("RestViolationRuleController -> getRestViolationRuleList");
		List<RestViolationRuleDto> restViolationRuleDto = this.restViolationRuleService.getRestViolationRuleList();
		return restViolationRuleDto;
	}
	
	@RequestMapping(value = "/restViolationRuleController/getRestViolationRuleEfectiveDateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getRestViolationRuleEffectiveDates(final Integer restViolationRuleId) throws Exception {
		logger.info("RestViolationRuleController -> getRestViolationRuleEffectiveDates");
		List<RulesEffectiveDateComboDto> restViolationRuleDtos = this.restViolationRuleService.getRestViolationRuleEffectiveDateList(restViolationRuleId);
		return restViolationRuleDtos;
	}
	
	@RequestMapping(value = "/restViolationRuleController/getRestViolationRuleDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	RestViolationRuleDetailDto getRestViolationRuleDetails(final Integer restViolationRuleId, String effectiveDate) throws Exception {
		logger.info("RestViolationRuleController -> getOtRuleHeaderDetails");
		effectiveDate = escapeHtml(effectiveDate);
		return this.restViolationRuleService.getRestViolationRuleDetailsList(restViolationRuleId, effectiveDate);
	}

	@RequestMapping(value = "/restViolationRuleController/saveOrUpdateRestViolationRule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	RestViolationRuleDto saveOrUpdateRestViolationRule(@RequestBody RestViolationRuleDto restViolationRuleDto) throws Exception {
		logger.info("RestViolationRuleController -> saveOrUpdateRestViolationRule");
		restViolationRuleDto = encodeClass(RestViolationRuleDto.class, restViolationRuleDto);
		return restViolationRuleService.saveOrUpdatRestViolationRule(restViolationRuleDto);
	}
	
	public void setRestViolationRuleService(RestViolationRuleService restViolationRuleService) {
		this.restViolationRuleService = restViolationRuleService;
	}

}
