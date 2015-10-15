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

import com.capspay.dto.combo.MPRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.MPRuleDetailDto;
import com.capspay.dto.rules.MPRulesDto;
import com.capspay.service.rules.MPRulesService;

/**
 * Rules - MP Rules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class MPRulesController {
	private static final Logger logger = LoggerFactory.getLogger(MPRulesController.class);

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
		List<MPRulesComboDto> mpRulesComboDtos = this.mpRulesService.getMPRulesComboList();
		return mpRulesComboDtos;
	}
	
	/**
	 * get all MP Rules list of Rules section(admin)
	 * 
	 * @return
	 */
	@RequestMapping(value = "/mpRulesController/getMPRulesList", method = RequestMethod.GET)
	public @ResponseBody
	List<MPRulesDto> getMPRulesList() {
		logger.info("MPRulesController -> getMPRulesList");
		List<MPRulesDto> mpRulesDtos = this.mpRulesService.getMPRulesList();
		return mpRulesDtos;
	}
	
	@RequestMapping(value = "/mpRulesController/getMPRulesEfectiveDateList", method = RequestMethod.GET)
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getMPRulesEffectiveDateList(final Long mpRuleId) {
		logger.info("MPRulesController -> getOtRuleEfectiveDateList");
		// mpRulesId = 228l;
		List<RulesEffectiveDateComboDto> mpRulesDtos = this.mpRulesService.getMPRulesEffectiveDateList(mpRuleId);
		return mpRulesDtos;
	}
	
	@RequestMapping(value = "/mpRulesController/getMPRuleDetailList", method = RequestMethod.GET)
	public @ResponseBody
	MPRuleDetailDto getMPRuleDetail(final Long mpRuleId, final Date effectiveDate) {
		logger.info("MPRulesController -> getOtRuleHeaderDetails");
		MPRuleDetailDto mpRuleDetailDto = new MPRuleDetailDto();
		return mpRuleDetailDto;
	}
	
	/**
	 * For adding/Updating/Deleting MP Rules
	 * 
	 */
	@RequestMapping(value = "/mpRulesController/saveOrUpdateMPRules", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	MPRulesDto saveOrUpdateMPRules(@RequestBody MPRulesDto mpRulesDto) {
		logger.info("MPRulesController -> saveOrUpdateMPRules");
		 try {
			 mpRulesDto = new MPRulesDto();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return mpRulesDto;
	}
	
	public void setMpRulesService(MPRulesService mpRulesService) {
		this.mpRulesService = mpRulesService;
	}

}
