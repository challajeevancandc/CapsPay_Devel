package com.capspay.controller.client;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.ClientsComboDto;
import com.capspay.service.client.ClientsService;

/**
 * Rules - OT Rules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ClientsController {

	private static final Logger logger = LoggerFactory
			.getLogger(ClientsController.class);

	@Autowired
	private ClientsService clientsService;

	/**
	 * To get the Clients combo list for Clients page (admin's
	 * client section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/clientsController/getClientsComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientsComboDto> getClientsComboList(Long id) {
		logger.info("ClientsController -> getClientsComboList");
		List<ClientsComboDto> clientsComboDtos = this.clientsService.getClientsComboList(id);
		return clientsComboDtos;
	}
	
	public void setClientsService(ClientsService clientsService) {
		this.clientsService = clientsService;
	}
	
	
}
