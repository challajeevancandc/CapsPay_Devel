package com.capspay.controller.client;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ClientExpenseCostCodeBudgetDto;
import com.capspay.dto.client.ClientExpenseCostCodeDto;
import com.capspay.service.client.ClientExpenseCostCodeService;



/**
 * Client Expense CostCode Controller
 * @author svangara
 *
 */

@RestController
public class ClientExpenseCostCodeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientExpenseCostCodeController.class);
	
	@Autowired
	ClientExpenseCostCodeService clientExpenseCostCodeService;
	
	/**
	 * get all Client Expense CostCode list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientExpenseCostCodeController/getClientExpenseCostCodeList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientExpenseCostCodeDto> getClientExpenseCostCodeList(@RequestParam Long clientId, @RequestParam Long contractId) throws Exception {
		logger.info("ClientExpenseCostCodeController -> getClientExpenseCostCodeList");
		List<ClientExpenseCostCodeDto> ClientExpenseCostCodeDtoList = new ArrayList<ClientExpenseCostCodeDto>();
		try {
			ClientExpenseCostCodeDtoList = clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId);
			return ClientExpenseCostCodeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Expense CostCode
	 * 
	 */
	@RequestMapping(value = "/clientExpenseCostCodeController/saveOrUpdateClientExpenseCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientExpenseCostCodeDto saveOrUpdateClientExpenseCostCode(@RequestBody ClientExpenseCostCodeDto clientExpenseCostCodeDto) throws Exception {
		logger.info("ClientExpenseCostCodeController -> saveOrUpdateClientExpenseCostCode");
		try {
			
			clientExpenseCostCodeDto = clientExpenseCostCodeService.saveOrUpdateClientExpenseCostCodeDto(clientExpenseCostCodeDto);
			return clientExpenseCostCodeDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/clientExpenseCostCodeController/getClientExpenseCostCodeBudgeList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientExpenseCostCodeBudgetDto> getClientExpenseCostCodeBudgeList() throws Exception {
		List<ClientExpenseCostCodeBudgetDto> clientExpenseCostCodeBudgetDtoList = new ArrayList<ClientExpenseCostCodeBudgetDto>();
		try {
			clientExpenseCostCodeBudgetDtoList = clientExpenseCostCodeService.getClientExpenseCostCodeBudgeList();
			return clientExpenseCostCodeBudgetDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setClientExpenseCostCodeService(ClientExpenseCostCodeService clientExpenseCostCodeService) {
		this.clientExpenseCostCodeService = clientExpenseCostCodeService;
	}
}
