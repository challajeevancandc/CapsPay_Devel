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
import com.capspay.dto.combo.OtLongDayRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtLongDayRuleDetailDto;
import com.capspay.dto.rules.OtLongDayRuleDto;
import com.capspay.service.rules.OTLongDayRuleService;

/**
 * Rules - OT Integer Day Rule Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class OtLongDayRuleController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(OtLongDayRuleController.class);

	@Autowired
	private OTLongDayRuleService otLongDayRuleService;

	/**
	 * To get the OTLongDayRule combo list for OTLongDayRule page (admin's
	 * rules section)
	 * 
	 * @author svangara
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/otLongDayRuleController/getOtLongDayRuleComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<OtLongDayRuleComboDto> getOTLongDayRuleComboList() throws Exception {
		logger.info("OTLongDayRuleController -> getOTLongDayRuleComboList");
		List<OtLongDayRuleComboDto> otLongDayRuleComboDtos = this.otLongDayRuleService.getOTLongDayRuleComboList();
		return otLongDayRuleComboDtos;
	}
	
	@RequestMapping(value = "/otLongDayRuleController/getOTLongDayRuleList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<OtLongDayRuleDto> getOTLongDayRuleList() throws Exception {
		logger.info("OTLongDayRuleController -> getOTLongDayRuleList");
		return this.otLongDayRuleService.getOTLongDayRuleList();
	}
	
	@RequestMapping(value = "/otLongDayRuleController/getOTLongDayRuleDetailList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<OtLongDayRuleDetailDto> getOTLongDayRuleDetailList(String effectiveDate, Integer otLongDayRuleId) throws Exception {
		logger.info("OTLongDayRuleController -> getOTLongDayRuleDetailList");
		effectiveDate = escapeHtml(effectiveDate);
		return this.otLongDayRuleService.getOTLongDayRuleDetailList(effectiveDate, otLongDayRuleId);
		
	}
	
	@RequestMapping(value = "/otLongDayRuleController/getOtLongDayRuleEfectiveDateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getOtLongDayRuleEfectiveDateList(Integer otLongDayRuleId) throws Exception {
		logger.info("OTLongDayRuleController -> getOtLongDayRuleEfectiveDateList");
		return this.otLongDayRuleService.getOtLongDayRuleEfectiveDateList(otLongDayRuleId);
	}

	@RequestMapping(value = "/otLongDayRuleController/saveOrUpdateOtLongDayRule", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public OtLongDayRuleDto saveOrUpdateOtLongDayRule(@RequestBody OtLongDayRuleDto otLongDayRuleDto) throws Exception {
		logger.info("OTLongDayRuleController -> saveOrUpdateOtLongDayRule");
		otLongDayRuleDto = encodeClass(OtLongDayRuleDto.class, otLongDayRuleDto);
		return this.otLongDayRuleService.saveOrUpdateOtLongDayRule(otLongDayRuleDto);
		
	}
	
	public void setOtLongDayRuleService(OTLongDayRuleService otLongDayRuleService) {
		this.otLongDayRuleService = otLongDayRuleService;
	}
}
