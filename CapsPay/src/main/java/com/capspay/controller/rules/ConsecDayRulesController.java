package com.capspay.controller.rules;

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

import com.capspay.dto.combo.ConsecDayRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayRulesDto;
import com.capspay.service.rules.ConsecDayRulesService;

/**
 * Rules - ConsecDayRules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ConsecDayRulesController {
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayRulesController.class);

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
		List<ConsecDayRulesComboDto> consecDayRulesComboDtos = this.consecDayRulesService.getConsecDayRulesComboList();
		return consecDayRulesComboDtos;
	}
	
	/**
	 * get all Consec Day Rules list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/consecDayRulesController/getConsecDayRuleList", method = RequestMethod.GET)
	public @ResponseBody
	List<ConsecDayRulesDto> getConsecDayRuleList() {
		List<ConsecDayRulesDto> consecDayRuleList = new ArrayList<ConsecDayRulesDto>();
		try {
			logger.info("ConsecDayRulesController -> getConsecDayRuleList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return consecDayRuleList;
	}
	
	@RequestMapping(value = "/consecDayRulesController/getConsecDayRuleEfectiveDateComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getConsecDayRuleEfectiveDateComboList(final Long consecutiveDayRuleId) {
		logger.info("ConsecDayRulesController -> getConsecDayRuleEfectiveDateComboList");
		//List<RulesEffectiveDateComboDto> consecDayRuleEffectiveDateList = this.consecDayRulesService.getConsecDayRuleEfectiveDateList(consecutiveDayRuleId);
		//return consecDayRuleEffectiveDateList;
		return null;
	}
	
	/**
	 * Get consecutive day rules detail
	 * 
	 */
	
	@RequestMapping(value = "/consecDayRulesController/getConsecDayRuleDetails", method = RequestMethod.GET)
	public @ResponseBody
	ConsecDayRulesDto getConsecDayRuleDetails(final Long consecutiveDayRuleId, final String effectiveDate) {
		logger.info("ConsecDayRulesController -> getConsecDayRuleDetails");
		//this.consecDayRulesService.getConsecDayRuleDetails(consecutiveDayRuleId, effectiveDate);
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Consec Day Rules
	 * 
	 */
	@RequestMapping(value = "/consecDayRulesController/saveOrUpdateConsecDayRule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ConsecDayRulesDto saveOrUpdateConsecDayRule(@RequestBody ConsecDayRulesDto consecDayRulesDto) {
		try {
			logger.info("ConsecDayRulesController -> saveOrUpdateConsecDayRule");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public void setConsecDayRulesService(ConsecDayRulesService consecDayRulesService) {
		this.consecDayRulesService = consecDayRulesService;
	}

}
