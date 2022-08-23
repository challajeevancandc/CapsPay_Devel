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
import com.capspay.dto.client.ClientOtherPayCostCodeDto;
import com.capspay.service.client.ClientOtherPayCostCodeService;



/**
 * Client Other Pay CostCode Controller
 * @author svangara
 *
 */

@RestController
public class ClientOtherPayCostCodeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientOtherPayCostCodeController.class);
	
	@Autowired
	ClientOtherPayCostCodeService clientOtherPayCostCodeService;
	
	/**
	 * get all Client Other Pay CostCode list of client section(admin)
	 */
	@RequestMapping(value = "/clientOtherPayCostCodeController/getClientOtherPayCostCodeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientOtherPayCostCodeDto> getClientOtherPayCostCodeList(@RequestParam Integer clientId, @RequestParam Integer contractId) throws Exception {
		logger.info("ClientOtherPayCostCodeController -> getClientOtherPayCostCodeList");
		List<ClientOtherPayCostCodeDto> ClientOtherPayCostCodeDtoList = new ArrayList<ClientOtherPayCostCodeDto>();
		try {
			ClientOtherPayCostCodeDtoList =  clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId);
			return ClientOtherPayCostCodeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Other Pay CostCode
	 * 
	 */
	@RequestMapping(value = "/clientOtherPayCostCodeController/saveOrUpdateClientOtherPayCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientOtherPayCostCodeDto saveOrUpdateClientOtherPayCostCode(@RequestBody ClientOtherPayCostCodeDto clientOtherPayCostCodeDto) throws Exception {
		logger.info("ClientOtherPayCostCodeController -> saveOrUpdateClientOtherPayCostCode");
		try {
			clientOtherPayCostCodeDto = encodeClass(ClientOtherPayCostCodeDto.class, clientOtherPayCostCodeDto);
			clientOtherPayCostCodeDto = clientOtherPayCostCodeService.saveOrUpdateClientExpenseCostCode(clientOtherPayCostCodeDto);
			return clientOtherPayCostCodeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setClientOtherPayCostCodeService(ClientOtherPayCostCodeService clientOtherPayCostCodeService) {
		this.clientOtherPayCostCodeService = clientOtherPayCostCodeService;
	}
	
}
