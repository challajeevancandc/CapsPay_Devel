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

import com.capspay.dto.combo.FringeRuleComboDto;
import com.capspay.dto.rules.FringeRuleDto;
import com.capspay.service.rules.FringeRuleService;

/**
 * Rules - Fringe Rule Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class FringeRuleController {
	private static final Logger logger = LoggerFactory.getLogger(FringeRuleController.class);

	@Autowired
	private FringeRuleService fringeRuleService;

	/**
	 * get all FringeRule list of setup section
	 * 
	 * @return
	 * @throws Exception 
	 */
	@RequestMapping(value = "/fringeRuleController/getFringeRuleList", method = RequestMethod.GET)
	@ResponseBody
	public List<FringeRuleDto> getFringeRuleList() throws Exception {
		logger.info("FringeRuleController -> getFringeRuleList");
		List<FringeRuleDto> fringeRuleDtos = fringeRuleService.getFringeRuleList();
		return fringeRuleDtos;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * fr_fringe_rule(FringeRule) table data
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/fringeRuleController/saveOrUpdateFringeRule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FringeRuleDto saveOrUpdateFringeRule(@RequestBody FringeRuleDto fringeRuleDto) throws Exception {
		logger.info("FringeRuleController -> saveOrUpdateFringeRule");
		fringeRuleDto = this.fringeRuleService.saveOrUpdateFringeRule(fringeRuleDto);
		fringeRuleDto.setSuccess(true);
		return fringeRuleDto;
		
	}

	/**
	 * To get the FringeRule combo list for FringeRule page (admin's rules
	 * section)
	 * 
	 * @author svangara
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/fringeRuleController/getFringeRuleComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<FringeRuleComboDto> getFringeRuleComboList() throws Exception {
		logger.info("FringeRuleController -> getFringeRuleComboList");
		List<FringeRuleComboDto> fringeRuleComboDtos = this.fringeRuleService.getFringeRuleComboList();
		return fringeRuleComboDtos;
	}

	public void setFringeRuleService(FringeRuleService fringeRuleService) {
		this.fringeRuleService = fringeRuleService;
	}

}
