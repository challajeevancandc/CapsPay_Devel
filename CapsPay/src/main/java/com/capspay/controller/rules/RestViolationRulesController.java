package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.RestViolationRulesComboDto;
import com.capspay.service.rules.RestViolationRulesService;

/**
 * Rules - OT Rules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class RestViolationRulesController {
	private static final Logger logger = LoggerFactory
			.getLogger(RestViolationRulesController.class);

	@Autowired
	private RestViolationRulesService restViolationRulesService;

	/**
	 * To get the RestViolationRules combo list for RestViolationRules page
	 * (admin's rules section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/restViolationRulesController/getRestViolationRulesComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<RestViolationRulesComboDto> getRestViolationRulesComboList() {
		logger.info("RestViolationRulesController -> getRestViolationRulesComboList");
		List<RestViolationRulesComboDto> restViolationRulesComboDtos = this.restViolationRulesService
				.getRestViolationRulesComboList();
		return restViolationRulesComboDtos;
	}

	public void setRestViolationRulesService(
			RestViolationRulesService restViolationRulesService) {
		this.restViolationRulesService = restViolationRulesService;
	}

}
