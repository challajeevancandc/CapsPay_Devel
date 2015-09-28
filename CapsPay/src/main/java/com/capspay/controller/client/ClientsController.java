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

import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientDto;
import com.capspay.service.client.ClientService;

/**
 * Clients - Clients Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ClientsController {

	private static final Logger logger = LoggerFactory.getLogger(ClientsController.class);

	@Autowired
	private ClientService clientsService;

	/**
	 * To get the Clients combo list for Clients page (admin's
	 * client section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/clientsController/getClientsComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientComboDto> getClientsComboList(final Long eorId, final String searchParam) {
		logger.info("ClientsController -> getClientsComboList");
		List<ClientComboDto> clientsComboDtos = this.clientsService.getClientComboList(eorId, searchParam);
		return clientsComboDtos;
	}
	
//	@RequestMapping(value = "/clientsController/getClientsList", method = RequestMethod.GET)
//	@ResponseBody
	List<ClientDto> getClientsLists(final Long eorId, final String filterParam, final String sortOrder, int offset) {
		logger.info("ClientsController -> getClientsComboList");
		if (offset <= 0) {
			offset = 500;
		}
		List<ClientDto> clientDtos = this.clientsService.getClientLists(eorId, filterParam, sortOrder, offset);
		return clientDtos;
	}
	
	// For adding/Updating/Deleting(means just update deleted column) Clients data
	@RequestMapping(value = "/clientsController/saveOrUpdateClients", method = RequestMethod.POST)
	public @ResponseBody
	ClientDto saveOrUpdateClients(@RequestBody ClientDto clientDto) {
		logger.info("clientsController -> saveOrUpdateClients");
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
		logger.info("clientsController -> getCurrentClientDetailByClientId");
		List<Object[]> currentClientDetailByClientId = new ArrayList<Object[]>();
		try {
			currentClientDetailByClientId = this.clientsService.getCurrentClientDetailByClientId(clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return currentClientDetailByClientId;
	}
		
	public void setClientsService(ClientService clientsService) {
		this.clientsService = clientsService;
	}
	
	
}
