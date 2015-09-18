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

import com.capspay.dto.client.ClientProdJobNumberDto;
import com.capspay.service.client.ClientProdJobNumberService;

/**
 * Clients - ClientProdJobNumberController
 * 
 * @author pdevi
 * 
 */
@RestController
public class ClientProdJobNumberController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientProdJobNumberController.class);

	@Autowired
	private ClientProdJobNumberService clientProdJobNumberService;

	/**
	 * get all ClientProdJobNumber list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/clientProdJobNumberController/getclientProdJobNumberList", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientProdJobNumberDto> getclientProdJobNumberList(final Long clientId) {
		logger.info("ClientProdJobNumberController -> getClientProdJobNumberList");
		List<ClientProdJobNumberDto> clientProdJobNumberDtos = new ArrayList<ClientProdJobNumberDto>();
		try {
			clientProdJobNumberDtos = clientProdJobNumberService.getClientProdJobNumberList(clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientProdJobNumberDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// ax_product_line(clientProdJobNumber) table data
	@RequestMapping(value = "/clientProdJobNumberController/saveOrUpdateclientProdJobNumber", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientProdJobNumberDto saveOrUpdateclientProdJobNumber(@RequestBody ClientProdJobNumberDto clientProdJobNumberDto) {
		try {
			logger.info("clientProdJobNumberController -> saveOrUpdateclientProdJobNumber");
			clientProdJobNumberDto = this.clientProdJobNumberService.saveOrUpdateClientProdJobNumber(clientProdJobNumberDto);
			return clientProdJobNumberDto;
		} catch (Exception e) {
			e.printStackTrace();
			return clientProdJobNumberDto;
		}
	}

	public void setclientProdJobNumberService(ClientProdJobNumberService clientProdJobNumberService) {
		this.clientProdJobNumberService = clientProdJobNumberService;
	}
}
