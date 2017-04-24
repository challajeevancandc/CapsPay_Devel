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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ClientProdJobNumberDto;
import com.capspay.service.client.ClientProdJobNumberService;

/**
 * Clients - ClientProdJobNumberController
 * 
 * @author pdevi
 * 
 */
@RestController
public class ClientProdJobNumberController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ClientProdJobNumberController.class);

	@Autowired
	private ClientProdJobNumberService clientProdJobNumberService;

	/**
	 * TO get all Client ProdJobNumber list of Client section
	 */
	@RequestMapping(value = "/clientProdJobNumberController/getclientProdJobNumberList", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientProdJobNumberDto> getclientProdJobNumberList(final Integer clientId) throws Exception {
		logger.info("ClientProdJobNumberController -> getClientProdJobNumberList");
		List<ClientProdJobNumberDto> clientProdJobNumberDtos = new ArrayList<ClientProdJobNumberDto>();
		try {
			clientProdJobNumberDtos = clientProdJobNumberService.getClientProdJobNumberList(clientId);
			return clientProdJobNumberDtos;
		} catch (Exception e) {
			throw e;
		}
		
	}

	// For adding/Updating/Deleting(means just update deleted column)

	@RequestMapping(value = "/clientProdJobNumberController/saveOrUpdateclientProdJobNumber", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientProdJobNumberDto saveOrUpdateclientProdJobNumber(@RequestBody ClientProdJobNumberDto clientProdJobNumberDto) throws Exception {
		logger.info("clientProdJobNumberController -> saveOrUpdateclientProdJobNumber");
		try {
			clientProdJobNumberDto = this.clientProdJobNumberService.saveOrUpdateClientProdJobNumber(clientProdJobNumberDto);
			return clientProdJobNumberDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/clientProdJobNumberController/getClientProdJobNumberComboList", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientProdJobNumberDto> getClientProdJobNumberComboList(Integer clientId) throws Exception {
		logger.info("ClientProdJobNumberController -> getClientProdJobNumberComboList");
		List<ClientProdJobNumberDto> clientProdJobNumberDtoList = null;
		try {
			clientProdJobNumberDtoList = clientProdJobNumberService.getClientProdJobNumberComboList(clientId);
			return clientProdJobNumberDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/clientProdJobNumberController/getClientProdJobNumberComboListForTimecard", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientProdJobNumberDto> getClientProdJobNumberComboListForTimecard(Integer clientId, Integer projectId, Integer batchId) throws Exception {
		logger.info("ClientProdJobNumberController -> getClientProdJobNumberComboList");
		List<ClientProdJobNumberDto> clientProdJobNumberDtoList = null;
		try {
			clientProdJobNumberDtoList = clientProdJobNumberService.getClientProdJobNumberComboListForTimecard(clientId, projectId, batchId);
			return clientProdJobNumberDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/clientProdJobNumberController/getClientProdJobNumberSearchList", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientProdJobNumberDto> getClientProdJobNumberSearchList(Integer clientId, String productionJobNumber, String productionJobNumberDescription) throws Exception {
		logger.info("ClientProdJobNumberController -> getClientProdJobNumberSearchList");
		List<ClientProdJobNumberDto> clientProdJobNumberDtoList = null;
		try {
			clientProdJobNumberDtoList = clientProdJobNumberService.getClientProdJobNumberSearchList(clientId, productionJobNumber, productionJobNumberDescription);
			return clientProdJobNumberDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setclientProdJobNumberService(ClientProdJobNumberService clientProdJobNumberService) {
		this.clientProdJobNumberService = clientProdJobNumberService;
	}
}
