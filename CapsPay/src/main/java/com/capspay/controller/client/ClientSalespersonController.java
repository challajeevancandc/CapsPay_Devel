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
import com.capspay.dto.client.ClientSalespersonDto;
import com.capspay.service.client.ClientSalespersonService;

/**
 * Client Salesperson Controller
 * @author svangara
 *
 */

@RestController
public class ClientSalespersonController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientSalespersonController.class);
	
	@Autowired
	private ClientSalespersonService clientSalespersonService;
	
	/**
	 * get all Client Salesperson list of client section(admin)
	 */
	@RequestMapping(value = "/clientSalespersonController/getClientSalespersonList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<ClientSalespersonDto> getClientSalespersonList(@RequestParam Integer clientId) throws Exception {
		logger.info("ClientSalespersonController -> getClientSalespersonList");
		List<ClientSalespersonDto> clientSalespersonDto = new ArrayList<ClientSalespersonDto>();
		try {
			clientSalespersonDto = clientSalespersonService.getClientSalespersonList(clientId);
			return clientSalespersonDto;

		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Salesperson
	 * 
	 */
	@RequestMapping(value = "/clientSalespersonController/saveOrUpdateClientSalesperson", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody ClientSalespersonDto saveOrUpdateClientSalesperson(@RequestBody ClientSalespersonDto clientSalespersonDto) throws Exception {
		logger.info("ClientSalespersonController -> saveOrUpdateClientSalesperson");
		try {		
			clientSalespersonDto = encodeClass(ClientSalespersonDto.class, clientSalespersonDto);
			clientSalespersonDto = this.clientSalespersonService.saveOrUpdateClientSalesperson(clientSalespersonDto);
			return clientSalespersonDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setClientSalespersonService(ClientSalespersonService clientSalespersonService) {
		this.clientSalespersonService = clientSalespersonService;
	}
	
}
