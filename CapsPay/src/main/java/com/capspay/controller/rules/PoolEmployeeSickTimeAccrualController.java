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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.rules.PoolEmployeeSickTimeAccrualDto;
import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;
import com.capspay.dto.rules.SickTimeAccrualRulesDto;
import com.capspay.service.rules.PoolEmployeeSickTimeAccrualService;

/**
 * Pool Employee Sick Time Accrual Rules Controller
 * @author svangara
 *
 */

@RestController
public class PoolEmployeeSickTimeAccrualController  extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(PoolEmployeeSickTimeAccrualController.class);
	
	@Autowired
	private PoolEmployeeSickTimeAccrualService poolEmployeeSickTimeAccrualService;
	/**
	 * get all Pool Employee Sick Time Accrual list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/poolEmployeeSickTimeAccrualController/getPoolEmployeeSickTimeAccrualList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<PoolEmployeeSickTimeAccrualDto> getPoolEmployeeSickTimeAccrualList(Integer sickTimeAccrualRuleId, Integer clientSickTimePoolId) throws Exception {
		logger.info("PoolEmployeeSickTimeAccrualController -> getPoolEmployeeSickTimeAccrualList");
		List<PoolEmployeeSickTimeAccrualDto> PoolEmployeeSickTimeAccrualList = new ArrayList<PoolEmployeeSickTimeAccrualDto>();
		try {					
			PoolEmployeeSickTimeAccrualList =this.poolEmployeeSickTimeAccrualService.getPoolEmployeeSickTimeAccrualList(sickTimeAccrualRuleId, clientSickTimePoolId);			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return PoolEmployeeSickTimeAccrualList;
	}
	
	@RequestMapping(value = "/poolEmployeeSickTimeAccrualController/getRuleNameByPoolId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<SickTimeAccrualRulesDto> getRuleNameByPoolId(Integer clientSickTimePoolId) throws Exception {
		logger.info("poolEmployeeSickTimeAccrualController -> getRuleNameByPoolId");
		List<SickTimeAccrualRulesDto> RuleNameByPoolIdList = new ArrayList<SickTimeAccrualRulesDto>();		
		try {			
			RuleNameByPoolIdList = this.poolEmployeeSickTimeAccrualService.getRuleNameByPoolId(clientSickTimePoolId);			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return RuleNameByPoolIdList;		
	}
	
	@RequestMapping(value = "/poolEmployeeSickTimeAccrualController/saveOrUpdatePoolEmployeeSickTimeAccrual", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	PoolEmployeeSickTimeAccrualDto saveOrUpdatePoolEmployeeSickTimeAccrual(@RequestBody PoolEmployeeSickTimeAccrualDto poolEmployeeSickTimeAccrualDto) throws Exception {
		logger.info("PoolEmployeeSickTimeAccrualController -> saveOrUpdatePoolEmployeeSickTimeAccrual");
		poolEmployeeSickTimeAccrualDto = encodeClass(PoolEmployeeSickTimeAccrualDto.class, poolEmployeeSickTimeAccrualDto);
		return this.poolEmployeeSickTimeAccrualService.saveOrUpdatePoolEmployeeSickTimeAccrual(poolEmployeeSickTimeAccrualDto);
	}

}