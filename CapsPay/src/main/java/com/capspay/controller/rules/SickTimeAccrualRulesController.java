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
import com.capspay.dto.rules.SickTimeAccrualRulesDto;
import com.capspay.service.rules.SickTimeAccrualRulesService;



/**
 * Sick Time Accrual Rules Controller
 * @author svangara
 *
 */

@RestController
public class SickTimeAccrualRulesController  extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(SickTimeAccrualRulesController.class);
	
	@Autowired
	private SickTimeAccrualRulesService sickTimeAccrualRulesService;
	/**
	 * get all Sick Time Accrual Rules list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/sickTimeAccrualRulesController/getSickTimeAccrualRulesList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesList() throws Exception {
		logger.info("SickTimeAccrualRulesController -> getSickTimeAccrualRulesList");
		return sickTimeAccrualRulesService.getSickTimeAccrualRulesList();
	}
	
	/**
	 * For adding/Updating/Deleting Sick Time Accrual Rules
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/sickTimeAccrualRulesController/saveOrUpdateSickTimeAccrualRules", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	SickTimeAccrualRulesDto saveOrUpdateSickTimeAccrualRules(@RequestBody SickTimeAccrualRulesDto sickTimeAccrualRulesDto) throws Exception {
		logger.info("SickTimeAccrualRulesController -> saveOrUpdateSickTimeAccrualRules");
		sickTimeAccrualRulesDto = encodeClass(SickTimeAccrualRulesDto.class, sickTimeAccrualRulesDto);
		return this.sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(sickTimeAccrualRulesDto);
	}

	@RequestMapping(value = "/sickTimeAccrualRulesController/getSickTimeAccrualRulesComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesComboList() throws Exception {
		logger.info("SickTimeAccrualRulesComboController -> getSickTimeAccrualRulesComboList");
		return sickTimeAccrualRulesService.getSickTimeAccrualRulesComboList();
	}
	
	public void setSickTimeAccrualRulesService(SickTimeAccrualRulesService sickTimeAccrualRulesService) {
		this.sickTimeAccrualRulesService = sickTimeAccrualRulesService;
	}
	
}
