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
import com.capspay.dto.client.ClientSalespersonDto;
import com.capspay.service.client.ClientSalespersonService;

/**
 * Client Salesperson Controller
 * @author svangara
 *
 */

@RestController
public class ClientSalespersonController {
	private static final Logger logger = LoggerFactory.getLogger(ClientSalespersonController.class);
	
	@Autowired
	private ClientSalespersonService clientSalespersonService;
	
	/**
	 * get all Client Salesperson list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientSalespersonController/getClientSalespersonList", method = RequestMethod.GET)
	public @ResponseBody List<ClientSalespersonDto> getClientSalespersonList(@RequestParam Long clientId) {
		List<ClientSalespersonDto> clientSalespersonDto = new ArrayList<ClientSalespersonDto>();
		logger.info("ClientSalespersonController -> getClientSalespersonList");
		try {
			clientSalespersonDto = clientSalespersonService.getClientSalespersonList(clientId);

		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientSalespersonDto;
	}
	
	/**
	 * For adding/Updating/Deleting Client Salesperson
	 * 
	 */
	@RequestMapping(value = "/clientSalespersonController/saveOrUpdateClientSalesperson", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody ClientSalespersonDto saveOrUpdateClientSalesperson(@RequestBody ClientSalespersonDto clientSalespersonDto) {
		logger.info("ClientSalespersonController -> saveOrUpdateClientSalesperson");
		try {			
			clientSalespersonDto = this.clientSalespersonService.saveOrUpdateClientSalesperson(clientSalespersonDto);
			return clientSalespersonDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientSalespersonDto;
	}

	public void setClientSalespersonService(ClientSalespersonService clientSalespersonService) {
		this.clientSalespersonService = clientSalespersonService;
	}
	
}
