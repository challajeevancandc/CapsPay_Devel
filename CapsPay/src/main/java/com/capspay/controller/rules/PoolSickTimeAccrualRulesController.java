<<<<<<< HEAD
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
import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;
import com.capspay.service.rules.PoolSickTimeAccrualRulesService;

/**
 * Pool Sick Time Accrual Rules Controller
 * @author svangara
 *
 */

@RestController
public class PoolSickTimeAccrualRulesController  extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(PoolSickTimeAccrualRulesController.class);
	
	@Autowired
	private PoolSickTimeAccrualRulesService poolSickTimeAccrualRulesService;
	/**
	 * get all Pool Sick Time Accrual Rules list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/poolSickTimeAccrualRulesController/getPoolSickTimeAccrualRulesList", method = RequestMethod.GET)
	public @ResponseBody
	List<PoolSickTimeAccrualRulesDto> getPoolSickTimeAccrualRulesList(Integer eorId) throws Exception {
		logger.info("PoolSickTimeAccrualRulesController -> getPoolSickTimeAccrualRulesList");
		return poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(eorId);
	}
	
	/**
	 * For adding/Updating/Deleting Sick Time Accrual Rules
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/poolSickTimeAccrualRulesController/saveOrUpdatePoolSickTimeAccrualRules", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	PoolSickTimeAccrualRulesDto saveOrUpdatePoolSickTimeAccrualRules(@RequestBody PoolSickTimeAccrualRulesDto poolSickTimeAccrualRulesDto) throws Exception {
		logger.info("PoolSickTimeAccrualRulesController -> saveOrUpdateSickTimeAccrualRules");
		return this.poolSickTimeAccrualRulesService.saveOrUpdatePoolSickTimeAccrualRules(poolSickTimeAccrualRulesDto);
	}

	public void setPoolSickTimeAccrualRulesService(PoolSickTimeAccrualRulesService poolSickTimeAccrualRulesService) {
		this.poolSickTimeAccrualRulesService = poolSickTimeAccrualRulesService;
	}
	
}
||||||| merged common ancestors
=======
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
import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;
import com.capspay.service.rules.PoolSickTimeAccrualRulesService;

/**
 * Pool Sick Time Accrual Rules Controller
 * @author svangara
 *
 */

@RestController
public class PoolSickTimeAccrualRulesController  extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(PoolSickTimeAccrualRulesController.class);
	
	@Autowired
	private PoolSickTimeAccrualRulesService poolSickTimeAccrualRulesService;
	/**
	 * get all Pool Sick Time Accrual Rules list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/poolSickTimeAccrualRulesController/getPoolSickTimeAccrualRulesList", method = RequestMethod.GET)
	public @ResponseBody
	List<PoolSickTimeAccrualRulesDto> getPoolSickTimeAccrualRulesList() throws Exception {
		logger.info("PoolSickTimeAccrualRulesController -> getPoolSickTimeAccrualRulesList");
		return poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList();
	}
	
	/**
	 * For adding/Updating/Deleting Sick Time Accrual Rules
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/poolSickTimeAccrualRulesController/saveOrUpdatePoolSickTimeAccrualRules", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	PoolSickTimeAccrualRulesDto saveOrUpdatePoolSickTimeAccrualRules(@RequestBody PoolSickTimeAccrualRulesDto poolSickTimeAccrualRulesDto) throws Exception {
		logger.info("PoolSickTimeAccrualRulesController -> saveOrUpdateSickTimeAccrualRules");
		return this.poolSickTimeAccrualRulesService.saveOrUpdatePoolSickTimeAccrualRules(poolSickTimeAccrualRulesDto);
	}

	public void setPoolSickTimeAccrualRulesService(PoolSickTimeAccrualRulesService poolSickTimeAccrualRulesService) {
		this.poolSickTimeAccrualRulesService = poolSickTimeAccrualRulesService;
	}
	
}
>>>>>>> dbcc228aa0f9476b480b6d40958dfd3f5541773e
