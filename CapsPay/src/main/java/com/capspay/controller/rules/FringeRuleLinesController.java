package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Fringe Rule Lines Controller
 * @author svangara
 *
 */

@RestController
public class FringeRuleLinesController {
	private static final Logger logger = LoggerFactory.getLogger(FringeRuleLinesController.class);
	
	/**
	 * get all Fringe Rule Lines list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/fringeRuleLinesController/getFringeRuleLinesList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getFringeRuleLinesList() {
		try {
			logger.info("FringeRuleLinesController -> getFringeRuleLinesList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Fringe Rule Lines
	 * 
	 */
	@RequestMapping(value = "/fringeRuleLinesController/saveOrUpdateFringeRuleLines", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateFringeRuleLines(@RequestBody Object object) {
		try {
			logger.info("FringeRuleLinesController -> saveOrUpdateFringeRuleLines");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
