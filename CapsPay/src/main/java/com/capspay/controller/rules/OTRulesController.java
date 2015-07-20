package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.OTRulesComboDto;
import com.capspay.service.rules.OTRulesService;

/**
 * Rules - OT Rules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class OTRulesController {
	private static final Logger logger = LoggerFactory
			.getLogger(OTRulesController.class);

	@Autowired
	private OTRulesService otRulesService;

	
	/**
	 * To get the OTRules combo list for OTRules page (admin's
	 * rules section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/otRulesController/getOTRulesComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<OTRulesComboDto> getOTRulesComboList() {
		logger.info("OTRulesController -> getOTRulesComboList");
		List<OTRulesComboDto> otRulesComboDtos = this.otRulesService.getOTRulesComboList();
		return otRulesComboDtos;
	}

	public void setOtRulesService(OTRulesService otRulesService) {
		this.otRulesService = otRulesService;
	}
	
}
