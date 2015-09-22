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

import com.capspay.dto.combo.ConsecDayRulesComboDto;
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

	@RequestMapping(value = "/consecDayRulesController/getConsecDayRulesList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getConsecDayRulesList() {
		try {
			logger.info("ConsecDayRulesController -> getConsecDayRulesList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Consec Day Rules
	 * 
	 */
	@RequestMapping(value = "/consecDayRulesController/saveOrUpdateConsecDayRules", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateConsecDayRules(@RequestBody Object object) {
		try {
			logger.info("ConsecDayRulesController -> saveOrUpdateConsecDayRules");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public void setConsecDayRulesService(ConsecDayRulesService consecDayRulesService) {
		this.consecDayRulesService = consecDayRulesService;
	}

}
