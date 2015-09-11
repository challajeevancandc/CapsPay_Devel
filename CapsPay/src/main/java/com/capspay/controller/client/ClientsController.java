package com.capspay.controller.client;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientDto;
import com.capspay.service.client.ClientService;

/**
 * Rules - OT Rules Controller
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
	
	List<ClientDto> getClientsLists(final Long eorId, final String filterParam, final String sortOrder, int offset) {
		logger.info("ClientsController -> getClientsComboList");
		if (offset <= 0) {
			offset = 500;
		}
		List<ClientDto> clientDtos = this.clientsService.getClientLists(eorId, filterParam, sortOrder, offset);
		return clientDtos;
	}
	
	public void setClientsService(ClientService clientsService) {
		this.clientsService = clientsService;
	}
	
	
}
