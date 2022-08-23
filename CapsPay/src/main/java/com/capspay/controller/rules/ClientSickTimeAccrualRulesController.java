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
import com.capspay.dto.rules.ClientSickTimeAccrualRulesDto;
import com.capspay.service.rules.ClientSickTimeAccrualRulesService;

/**
 * Client Sick Time Accrual Rules Controller
 * @author svangara
 *
 */

@RestController
public class ClientSickTimeAccrualRulesController  extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ClientSickTimeAccrualRulesController.class);
	
	@Autowired
	private ClientSickTimeAccrualRulesService clientSickTimeAccrualRulesService;
	/**
	 * get all Client Sick Time Accrual Rules list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/clientSickTimeAccrualRulesController/getClientSickTimeAccrualRulesList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientSickTimeAccrualRulesDto> getClientSickTimeAccrualRulesList(Integer clientId) throws Exception {
		logger.info("ClientSickTimeAccrualRulesController -> getClientSickTimeAccrualRulesList");
		return clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(clientId);
	}
	
	/**
	 * For adding/Updating/Deleting Sick Time Accrual Rules
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/clientSickTimeAccrualRulesController/saveOrUpdateClientSickTimeAccrualRules", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientSickTimeAccrualRulesDto saveOrUpdateClientSickTimeAccrualRules(@RequestBody ClientSickTimeAccrualRulesDto clientSickTimeAccrualRulesDto) throws Exception {
		logger.info("ClientSickTimeAccrualRulesController -> saveOrUpdateSickTimeAccrualRules");
		clientSickTimeAccrualRulesDto = encodeClass(ClientSickTimeAccrualRulesDto.class, clientSickTimeAccrualRulesDto);
		return this.clientSickTimeAccrualRulesService.saveOrUpdateClientSickTimeAccrualRules(clientSickTimeAccrualRulesDto);
	}

	public void setClientSickTimeAccrualRulesService(ClientSickTimeAccrualRulesService clientSickTimeAccrualRulesService) {
		this.clientSickTimeAccrualRulesService = clientSickTimeAccrualRulesService;
	}
	
}
