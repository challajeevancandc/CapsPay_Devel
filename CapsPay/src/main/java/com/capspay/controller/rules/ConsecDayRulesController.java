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
import com.capspay.dto.combo.ConsecDayRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayRulesDetailDto;
import com.capspay.dto.rules.ConsecDayRuleDto;
import com.capspay.service.rules.ConsecDayRulesService;

/**
 * Rules - ConsecDayRules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ConsecDayRulesController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayRulesController.class);

	@Autowired
	private ConsecDayRulesService consecDayRulesService;

	/**
	 * To get the ConsecDayRules combo list for ConsecDayRules page (admin's
	 * rules section)
	 * 
	 * @author svangara
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/consecDayRulesController/getConsecDayRulesComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ConsecDayRulesComboDto> getConsecDayRulesComboList() throws Exception {
		logger.info("ConsecDayRulesController -> getConsecDayRulesComboList");
		List<ConsecDayRulesComboDto> consecDayRulesComboDtos = this.consecDayRulesService.getConsecDayRulesComboList();
		return consecDayRulesComboDtos;
	}
	
	/**
	 * get all Consec Day Rules list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/consecDayRulesController/getConsecDayRuleList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ConsecDayRuleDto> getConsecDayRuleList() throws Exception {
		logger.info("ConsecDayRulesController -> getConsecDayRuleList");
		return this.consecDayRulesService.getConsecDayRuleList();
	}
	
	@RequestMapping(value = "/consecDayRulesController/getConsecDayRuleEfectiveDateComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getConsecDayRuleEfectiveDateComboList(final Integer consecutiveDayRuleId) throws Exception {
		logger.info("ConsecDayRulesController -> getConsecDayRuleEfectiveDateComboList");
		List<RulesEffectiveDateComboDto> consecDayRuleEffectiveDateList = this.consecDayRulesService.getConsecDayRuleEfectiveDateList(consecutiveDayRuleId);
		return consecDayRuleEffectiveDateList;
	}
	
	/**
	 * Get consecutive day rules detail
	 * 
	 */
	
	@RequestMapping(value = "/consecDayRulesController/getConsecDayRuleHeaderDetailsList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ConsecDayRulesDetailDto> getConsecDayRuleHeaderDetailsList(final Integer consecutiveDayRuleId, String effectiveDate) throws Exception {
		logger.info("ConsecDayRulesController -> getConsecDayRuleDetails");
		effectiveDate = escapeHtml(effectiveDate);
		return this.consecDayRulesService.getConsecDayRuleHeaderDetailsList(consecutiveDayRuleId, effectiveDate);
	}
	
	/**
	 * For adding/Updating/Deleting Consec Day Rules
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/consecDayRulesController/saveOrUpdateConsecDayRule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ConsecDayRuleDto saveOrUpdateConsecDayRule(@RequestBody ConsecDayRuleDto consecDayRulesDto) throws Exception {
		logger.info("ConsecDayRulesController -> saveOrUpdateConsecDayRule");
		consecDayRulesDto = encodeClass(ConsecDayRuleDto.class, consecDayRulesDto);
		return this.consecDayRulesService.saveOrUpdateConsecDayRules(consecDayRulesDto);
	}

	public void setConsecDayRulesService(ConsecDayRulesService consecDayRulesService) {
		this.consecDayRulesService = consecDayRulesService;
	}

}
