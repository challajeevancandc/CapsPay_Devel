package com.capspay.controller.rules;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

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
public class OtRulesController {
	private static final Logger logger = LoggerFactory.getLogger(OtRulesController.class);

	@Autowired
	private OtRuleService otRuleService;

	
	/**
	 * To get the OTRules combo list for OTRules page (admin's
	 * rules section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/otRulesController/getOtRulesComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<OtRuleComboDto> getOtRulesComboList() {
		logger.info("OTRulesController -> getOtRulesComboList");
		List<OtRuleComboDto> otRulesComboDtos = this.otRuleService.getOtRuleComboList();
		return otRulesComboDtos;
	}
	
	@RequestMapping(value = "/otRulesController/getOtRuleList", method = RequestMethod.GET)
	public @ResponseBody
	List<OtRuleDto> getOtRuleList() {
		logger.info("OTRulesController -> getOtRuleList");
		List<OtRuleDto> otRuleDtos = this.otRuleService.getOtRuleList();
		return otRuleDtos;
	}
	
	@RequestMapping(value = "/otRulesController/getOtRuleEfectiveDateList", method = RequestMethod.GET)
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getOtRuleEffectiveDates(final Long otRuleId) {
		logger.info("OTRulesController -> getOtRuleEfectiveDateList");
		// otRuleId = 228l;
		List<RulesEffectiveDateComboDto> otRuleDtos = this.otRuleService.getOtRuleEffectiveDateList(otRuleId);
		return otRuleDtos;
	}
	
	@RequestMapping(value = "/otRulesController/getOtRuleHeaderDetails", method = RequestMethod.GET)
	public @ResponseBody
	List<OtRuleHeaderDto> getOtRuleHeaderDetails(final Long otRuleId, final Date effectiveDate) {
		logger.info("OTRulesController -> getOtRuleHeaderDetails");
		return this.otRuleService.getOtHeaderDetailsList(otRuleId, effectiveDate);
	}
	
	//@RequestMapping(value = "/otRulesController/saveOrUpdateOtRule", method = RequestMethod.GET)
	@RequestMapping(value = "/otRulesController/saveOrUpdateOtRule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	OtRuleDto saveOrUpdateOtRule(@RequestBody OtRuleDto otRuleDto) {
		logger.info("OTRulesController -> saveOrUpdateOtRule");
		 try {
			 otRuleDto = new OtRuleDto();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otRuleDto;
	}

	public void setOtRuleService(OtRuleService otRuleService) {
		this.otRuleService = otRuleService;
	}
}
