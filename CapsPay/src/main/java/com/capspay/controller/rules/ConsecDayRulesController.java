package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.ConsecDayRulesComboDto;
import com.capspay.service.rules.ConsecDayRulesService;

/**
 * Rules - ConsecDayRules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ConsecDayRulesController {
	private static final Logger logger = LoggerFactory
			.getLogger(ConsecDayRulesController.class);

	@Autowired
	private ConsecDayRulesService consecDayRulesService;

	/**
	 * To get the ConsecDayRules combo list for ConsecDayRules page (admin's
	 * rules section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/consecDayRulesController/getConsecDayRulesComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ConsecDayRulesComboDto> getConsecDayRulesComboList() {
		logger.info("ConsecDayRulesController -> getConsecDayRulesComboList");
		List<ConsecDayRulesComboDto> consecDayRulesComboDtos = this.consecDayRulesService
				.getConsecDayRulesComboList();
		return consecDayRulesComboDtos;
	}

	public void setConsecDayRulesService(
			ConsecDayRulesService consecDayRulesService) {
		this.consecDayRulesService = consecDayRulesService;
	}

}
