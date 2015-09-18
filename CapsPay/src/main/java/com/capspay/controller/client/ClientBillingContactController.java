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

import com.capspay.dto.client.ClientBillingContactDto;
import com.capspay.service.client.ClientBillingContactService;



/**
 * Client Billing Contact Controller
 * @author svangara
 *
 */

@RestController
public class ClientBillingContactController {
	private static final Logger logger = LoggerFactory.getLogger(ClientBillingContactController.class);
	
	@Autowired
	private ClientBillingContactService clientBillingContactService;
	/**
	 * get all Client Billing Contact list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientBillingContactController/getClientBillingContactList", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientBillingContactDto> getClientBillingContactList(Long clientId) {
		List<ClientBillingContactDto> clientBillingContactDtos = null;
		try {
			logger.info("ClientBillingContactController -> getClientBillingContactList");
			clientBillingContactDtos = clientBillingContactService.getClientBillingContactList(clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBillingContactDtos;
	}
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 * 
	 */
	@RequestMapping(value = "/clientBillingContactController/saveOrUpdateClientBillingContact", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientBillingContactDto saveOrUpdateClientBillingContact(@RequestBody ClientBillingContactDto clientBillingContactDto) {
		try {
			logger.info("ClientBillingContactController -> saveOrUpdateClientBillingContact");
			clientBillingContactDto = this.clientBillingContactService.saveOrUpdateClientBillingContact(clientBillingContactDto);
			return clientBillingContactDto;
		} catch (Exception e) {
			e.printStackTrace();
			return clientBillingContactDto;
		}
	}

	public void setClientBillingContactService(ClientBillingContactService clientBillingContactService) {
		this.clientBillingContactService = clientBillingContactService;
	}
	
}
