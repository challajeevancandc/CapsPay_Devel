package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.OTLongDayRuleComboDto;
import com.capspay.service.rules.OTLongDayRuleService;

/**
 * Rules - OT Long Day Rule Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class OTLongDayRuleController {
	private static final Logger logger = LoggerFactory
			.getLogger(OTLongDayRuleController.class);

	@Autowired
	private OTLongDayRuleService otLongDayRuleService;

	
	/**
	 * To get the OTLongDayRule combo list for OTLongDayRule page (admin's
	 * rules section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/otLongDayRuleController/getOTLongDayRuleComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<OTLongDayRuleComboDto> getOTLongDayRuleComboList() {
		logger.info("OTLongDayRuleController -> getOTLongDayRuleComboList");
		List<OTLongDayRuleComboDto> otLongDayRuleComboDtos = this.otLongDayRuleService.getOTLongDayRuleComboList();
		return otLongDayRuleComboDtos;
	}
	
	
	public void setOtLongDayRuleService(OTLongDayRuleService otLongDayRuleService) {
		this.otLongDayRuleService = otLongDayRuleService;
	}
	
	
}
