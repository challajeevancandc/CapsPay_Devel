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

import com.capspay.dto.combo.ClientDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.service.client.ClientService;

/**
 * Clients - Clients Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ClientController {

	private static final Logger logger = LoggerFactory.getLogger(ClientController.class);

	@Autowired
	private ClientService clientService;

	/**
	 * To get the Clients combo list for Clients page (admin's
	 * client section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/clientController/clientHeaderComboDtoList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientHeaderComboDto> getClientHeaderComboList(Long eorId, Long clientId, String clientName) {
		logger.info("ClientController -> getClientHeaderComboList");
		List<ClientHeaderComboDto> clientHeaderComboDtoList = new ArrayList<ClientHeaderComboDto>();
		try {
			clientHeaderComboDtoList = this.clientService.getClientHeaderComboList(eorId, clientId, clientName);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientHeaderComboDtoList;
	}
	
//	@RequestMapping(value = "/clientsController/getClientsList", method = RequestMethod.GET)
//	@ResponseBody
	List<ClientDto> getClientsLists(final Long eorId, final String filterParam, final String sortOrder, int offset) {
		logger.info("ClientController -> getClientsComboList");
		if (offset <= 0) {
			offset = 500;
		}
		List<ClientDto> clientDtos = this.clientService.getClientLists(eorId, filterParam, sortOrder, offset);
		return clientDtos;
	}
	
	// For adding/Updating/Deleting(means just update deleted column) Clients data
	@RequestMapping(value = "/clientsController/saveOrUpdateClients", method = RequestMethod.POST)
	public @ResponseBody
	ClientDto saveOrUpdateClients(@RequestBody ClientDto clientDto) {
		logger.info("clientController -> saveOrUpdateClients");
		try {
		} catch (Exception e) {
			e.printStackTrace();
		}
		//return clientDto;
		return null;
	}
	
	@RequestMapping(value = "/clientsController/getCurrentClientDetailByClientId", method = RequestMethod.GET)
	public @ResponseBody
	List<Object[]> getCurrentClientDetailByClientId(final Long clientId) {
		logger.info("clientController -> getCurrentClientDetailByClientId");
		List<Object[]> currentClientDetailByClientId = new ArrayList<Object[]>();
		try {
			currentClientDetailByClientId = this.clientService.getCurrentClientDetailByClientId(clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return currentClientDetailByClientId;
	}

	public void setClientService(ClientService clientService) {
		this.clientService = clientService;
	}
		
}
