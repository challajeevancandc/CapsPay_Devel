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

import com.capspay.dto.rules.SickTimeAccrualRulesDto;
import com.capspay.service.rules.SickTimeAccrualRulesService;



/**
 * Sick Time Accrual Rules Controller
 * @author svangara
 *
 */

@RestController
public class SickTimeAccrualRulesController {

	private static final Logger logger = LoggerFactory.getLogger(SickTimeAccrualRulesController.class);
	
	@Autowired
	private SickTimeAccrualRulesService sickTimeAccrualRulesService;
	/**
	 * get all Sick Time Accrual Rules list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/sickTimeAccrualRulesController/getSickTimeAccrualRulesList", method = RequestMethod.GET)
	public @ResponseBody
	List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesList() {
		logger.info("SickTimeAccrualRulesController -> getSickTimeAccrualRulesList");
		List<SickTimeAccrualRulesDto> sickTimeAccrualRulesDto = new ArrayList<SickTimeAccrualRulesDto>();
		try {
			sickTimeAccrualRulesDto = sickTimeAccrualRulesService.getSickTimeAccrualRulesList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return sickTimeAccrualRulesDto;
	}
	
	/**
	 * For adding/Updating/Deleting Sick Time Accrual Rules
	 * 
	 */
	@RequestMapping(value = "/sickTimeAccrualRulesController/saveOrUpdateSickTimeAccrualRules", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	SickTimeAccrualRulesDto saveOrUpdateSickTimeAccrualRules(@RequestBody SickTimeAccrualRulesDto sickTimeAccrualRulesDto) {
		try {
			logger.info("SickTimeAccrualRulesController -> saveOrUpdateSickTimeAccrualRules");
			sickTimeAccrualRulesDto = this.sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(sickTimeAccrualRulesDto);
			return sickTimeAccrualRulesDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return sickTimeAccrualRulesDto;
	}

	public void setSickTimeAccrualRulesService(SickTimeAccrualRulesService sickTimeAccrualRulesService) {
		this.sickTimeAccrualRulesService = sickTimeAccrualRulesService;
	}
	
}
