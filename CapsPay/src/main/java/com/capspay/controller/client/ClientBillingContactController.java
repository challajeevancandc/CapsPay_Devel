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
import com.capspay.dto.client.ClientBillingContactDto;
import com.capspay.service.client.ClientBillingContactService;


/**
 * Client Billing Contact Controller
 * @author svangara
 *
 */
@RestController
public class ClientBillingContactController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBillingContactController.class);
	
	@Autowired
	private ClientBillingContactService clientBillingContactService;
	/**
	 * get all Client Billing Contact list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientBillingContactController/getClientBillingContactList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ClientBillingContactDto> getClientBillingContactList(Integer clientId) throws Exception {
		logger.info("ClientBillingContactController -> getClientBillingContactList");
		List<ClientBillingContactDto> clientBillingContactDtos = null;
		try {
			clientBillingContactDtos = clientBillingContactService.getClientBillingContactList(clientId);
			return clientBillingContactDtos;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 * 
	 */
	@RequestMapping(value = "/clientBillingContactController/saveOrUpdateClientBillingContact", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientBillingContactDto saveOrUpdateClientBillingContact(@RequestBody ClientBillingContactDto clientBillingContactDto) throws Exception {
		logger.info("ClientBillingContactController -> saveOrUpdateClientBillingContact");
		try {
			clientBillingContactDto = encodeClass(ClientBillingContactDto.class, clientBillingContactDto);
			clientBillingContactDto = this.clientBillingContactService.saveOrUpdateClientBillingContact(clientBillingContactDto);
			return clientBillingContactDto;
		} catch (Exception e) {
		    throw e;
		}
	}

	@RequestMapping(value = "/clientBillingContactController/getClientBillingContactComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ClientBillingContactDto> getClientBillingContactComboList(Integer clientId) throws Exception {
		logger.info("ClientBillingContactController -> getClientBillingContactComboList");
		List<ClientBillingContactDto> clientBillingContactComboDto = null;
		try {
			clientBillingContactComboDto = clientBillingContactService.getClientBillingContactComboList(clientId);
			return clientBillingContactComboDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setClientBillingContactService(ClientBillingContactService clientBillingContactService) {
		this.clientBillingContactService = clientBillingContactService;
	}
	
}
