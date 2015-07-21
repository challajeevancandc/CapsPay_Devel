package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.FringeRuleComboDto;
import com.capspay.service.rules.FringeRuleService;

/**
 * Rules - Fringe Rule Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class FringeRuleController {
	private static final Logger logger = LoggerFactory
			.getLogger(FringeRuleController.class);

	@Autowired
	private FringeRuleService fringeRuleService;

	/**
	 * To get the FringeRule combo list for FringeRule page (admin's rules
	 * section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/fringeRuleController/getFringeRuleComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<FringeRuleComboDto> getFringeRuleComboList() {
		logger.info("FringeRuleController -> getFringeRuleComboList");
		List<FringeRuleComboDto> fringeRuleComboDtos = this.fringeRuleService
				.getFringeRuleComboList();
		return fringeRuleComboDtos;
	}

	public void setFringeRuleService(FringeRuleService fringeRuleService) {
		this.fringeRuleService = fringeRuleService;
	}

}
