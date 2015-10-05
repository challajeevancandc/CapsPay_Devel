package com.capspay.controller.client;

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

import com.capspay.dto.client.ClientContractDto;
import com.capspay.service.client.ClientContractService;

/**
 * Client Contracts Controller
 * @author svangara
 *
 */

@RestController
public class ClientContractsController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientContractsController.class);
	
	@Autowired
	private ClientContractService clientContractService;
	
	/**
	 * get all Client Contracts list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientContractsController/getClientContractsList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientContractDto> getClientContractsList(final Long clientId) {
		logger.info("ClientContractsController -> getClientContractsList");
		List<ClientContractDto> clientContractDto= new ArrayList<ClientContractDto>();
		try {
			clientContractDto = clientContractService.getClientContractsList(clientId); 

		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientContractDto;
	}
	
	/**
	 * For adding/Updating/Deleting Client Contracts
	 * 
	 */
	@RequestMapping(value = "/clientContractsController/saveOrUpdateClientContract", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientContractDto saveOrUpdateClientContracts(@RequestBody ClientContractDto clientContractDto) {
		logger.info("ClientContractsController -> saveOrUpdateClientContracts");
		try {
				clientContractDto = clientContractService.saveOrUpdateClientContracts(clientContractDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientContractDto;
	}
}
