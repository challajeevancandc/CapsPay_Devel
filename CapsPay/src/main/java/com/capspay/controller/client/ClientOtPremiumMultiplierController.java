package com.capspay.controller.client;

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
import com.capspay.dto.client.ClientOtPremiumMultiplierDto;
import com.capspay.service.client.ClientOtPremiumMultiplierService;




/**
 * Client Ot Premium Multiplier Controller
 * @author svangara
 *
 */

@RestController
public class ClientOtPremiumMultiplierController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientOtPremiumMultiplierController.class);
	
	@Autowired
	private ClientOtPremiumMultiplierService clientOtPremiumMultiplierService;
	
	/**
	 * get all Client Truck Loading Date list of client section(admin)
	 */
	@RequestMapping(value = "/clientOtPremiumMultiplierController/getClientOtPremiumMultiplierList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ClientOtPremiumMultiplierDto> getClientOtPremiumMultiplierList(Integer clientId, Integer otPremiumBasedOn) throws Exception {
		logger.info("ClientOtPremiumMultiplierController -> getClientOtPremiumMultiplierList");
		List<ClientOtPremiumMultiplierDto> clientOtPremiumMultiplierDtos = null;
		try {
			clientOtPremiumMultiplierDtos = clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(clientId, otPremiumBasedOn);
			return clientOtPremiumMultiplierDtos;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Truck Loading Date
	 * 
	 */
	@RequestMapping(value = "/clientOtPremiumMultiplierController/saveOrUpdateClientOtPremiumMultiplier", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientOtPremiumMultiplierDto saveOrUpdateClientOtPremiumMultiplier(@RequestBody ClientOtPremiumMultiplierDto clientOtPremiumMultiplierDto) throws Exception {
		logger.info("ClientOtPremiumMultiplierController -> saveOrUpdateClientOtPremiumMultiplier");
		try {
			clientOtPremiumMultiplierDto = encodeClass(ClientOtPremiumMultiplierDto.class, clientOtPremiumMultiplierDto);
			clientOtPremiumMultiplierDto = this.clientOtPremiumMultiplierService.saveOrUpdateClientOtPremiumMultiplier(clientOtPremiumMultiplierDto);
			return clientOtPremiumMultiplierDto;
		} catch (Exception e) {
		    throw e;
		}
	}

	public void setClientOtPremiumMultiplierService(ClientOtPremiumMultiplierService clientOtPremiumMultiplierService) {
		this.clientOtPremiumMultiplierService = clientOtPremiumMultiplierService;
	}
	
}
