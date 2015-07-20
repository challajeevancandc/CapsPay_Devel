package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.MPRulesComboDto;
import com.capspay.service.rules.MPRulesService;

/**
 * Rules - MP Rules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class MPRulesController {
	private static final Logger logger = LoggerFactory
			.getLogger(MPRulesController.class);

	@Autowired
	private MPRulesService mpRulesService;

	/**
	 * To get the MPRules combo list for MPRules page (admin's rules section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/mpRulesController/getMPRulesComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<MPRulesComboDto> getMPRulesComboList() {
		logger.info("MPRulesController -> getMPRulesComboList");
		List<MPRulesComboDto> mpRulesComboDtos = this.mpRulesService
				.getMPRulesComboList();
		return mpRulesComboDtos;
	}

	public void setMpRulesService(MPRulesService mpRulesService) {
		this.mpRulesService = mpRulesService;
	}

}
