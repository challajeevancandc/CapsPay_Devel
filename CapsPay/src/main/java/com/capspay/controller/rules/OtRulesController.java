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
import com.capspay.dto.combo.OtRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtRuleDto;
import com.capspay.dto.rules.OtRuleHeaderDto;
import com.capspay.service.rules.OtRuleService;

/**
 * Rules - OT Rules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class OtRulesController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(OtRulesController.class);

	@Autowired
	private OtRuleService otRuleService;

	
	/**
	 * To get the OTRules combo list for OTRules page (admin's
	 * rules section)
	 * 
	 * @author svangara
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/otRulesController/getOtRulesComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<OtRuleComboDto> getOtRulesComboList() throws Exception {
		logger.info("OTRulesController -> getOtRulesComboList");
		List<OtRuleComboDto> otRulesComboDtos = this.otRuleService.getOtRuleComboList();
		return otRulesComboDtos;
	}
	
	@RequestMapping(value = "/otRulesController/getOtRuleList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<OtRuleDto> getOtRuleList() throws Exception {
		logger.info("OTRulesController -> getOtRuleList");
		List<OtRuleDto> otRuleDtos = this.otRuleService.getOtRuleList();
		return otRuleDtos;
	}
	
	@RequestMapping(value = "/otRulesController/getOtRuleEfectiveDateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getOtRuleEffectiveDates(final Integer otRuleId) throws Exception {
		logger.info("OTRulesController -> getOtRuleEfectiveDateList");
		// otRuleId = 228l;
		List<RulesEffectiveDateComboDto> otRuleDtos = this.otRuleService.getOtRuleEffectiveDateList(otRuleId);
		return otRuleDtos;
	}
	
	@RequestMapping(value = "/otRulesController/getOtRuleHeaderDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	OtRuleHeaderDto getOtRuleHeaderDetails(final Integer otRuleId, String effectiveDate) throws Exception {
		logger.info("OTRulesController -> getOtRuleHeaderDetails");
		effectiveDate = escapeHtml(effectiveDate);
		return this.otRuleService.getOtHeaderDetailsList(otRuleId, effectiveDate);
	}

	@RequestMapping(value = "/otRulesController/saveOrUpdateOtRule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	OtRuleDto saveOrUpdateOtRule(@RequestBody OtRuleDto otRuleDto) throws Exception {
		logger.info("OTRulesController -> saveOrUpdateOtRule");
		otRuleDto = encodeClass(OtRuleDto.class, otRuleDto);
		return otRuleService.saveOrUpdateOtRule(otRuleDto);
	}

	public void setOtRuleService(OtRuleService otRuleService) {
		this.otRuleService = otRuleService;
	}
}
