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
import com.capspay.dto.combo.MPRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.MpRuleDto;
import com.capspay.dto.rules.MpRuleHeaderDto;
import com.capspay.service.rules.MpRuleService;

/**
 * Rules - MP Rules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class MpRuleController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(MpRuleController.class);

	@Autowired
	private MpRuleService mpRuleService;

	/**
	 * To get the MPRules combo list for MPRules page (admin's rules section)
	 * 
	 * @author svangara
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/mpRulesController/getMPRulesComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<MPRulesComboDto> getMPRulesComboList() throws Exception {
		logger.info("MpRulesController -> getMPRulesComboList");
		List<MPRulesComboDto> mpRulesComboDtos = this.mpRuleService.getMPRulesComboList();
		return mpRulesComboDtos;
	}
	
	/**
	 * get all MP Rules list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */
	@RequestMapping(value = "/mpRulesController/getMPRulesList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<MpRuleDto> getMPRulesList() throws Exception {
		logger.info("MpRulesController -> getMPRulesList");
		List<MpRuleDto> mpRulesDtos = this.mpRuleService.getMPRulesList();
		return mpRulesDtos;
	}
	
	@RequestMapping(value = "/mpRulesController/getMPRulesEfectiveDateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getMPRulesEffectiveDates(final Integer mpRuleId) throws Exception {
		logger.info("MpRulesController -> getOtRuleEffectiveDates");
		List<RulesEffectiveDateComboDto> mpRulesDtos = this.mpRuleService.getMPRulesEffectiveDates(mpRuleId);
		return mpRulesDtos;
	}
	
	
	@RequestMapping(value = "/mpRulesController/getMPRuleDetailList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	MpRuleHeaderDto getMpHeaderDetailsList(final Integer mpRuleId, String effectiveDate) throws Exception {
		logger.info("MpRuleController -> getMpHeaderDetailsList");
		effectiveDate = escapeHtml(effectiveDate);
		return this.mpRuleService.getMpHeaderDetailsList(mpRuleId, effectiveDate);
	}

	@RequestMapping(value = "/mpRulesController/saveOrUpdateMpRule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	MpRuleDto saveOrUpdateMpRule(@RequestBody MpRuleDto mpRuleDto) throws Exception {
		logger.info("MpRuleController -> saveOrUpdateMpRule");
		mpRuleDto = encodeClass(MpRuleDto.class, mpRuleDto);
		return mpRuleService.saveOrUpdateMpRule(mpRuleDto);
	}
	
	public void setMpRulesService(MpRuleService mpRuleService) {
		this.mpRuleService = mpRuleService;
	}

}
