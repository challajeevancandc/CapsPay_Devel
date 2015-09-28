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

import com.capspay.dto.client.ClientCoordinatorsDto;
import com.capspay.service.client.ClientCoordinatorsService;



/**
 * Client Coordinator Controller
 * @author svangara
 *
 */

@RestController
public class ClientCoordinatorController {
	private static final Logger logger = LoggerFactory.getLogger(ClientCoordinatorController.class);
	
	@Autowired
	private ClientCoordinatorsService clientCoordinatorsService;
	
	/**
	 * get all Client Coordinator list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientCoordinatorController/getClientCoordinatorList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientCoordinatorsDto> getClientCoordinatorList(@RequestParam Long clientId) {
		logger.info("ClientCoordinatorController -> getClientCoordinatorList");
		
		List<ClientCoordinatorsDto> clientCoordinatorsDto = new ArrayList<ClientCoordinatorsDto>();
		try {
			clientCoordinatorsDto = clientCoordinatorsService.getClientCoordinatorsList(clientId);

		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientCoordinatorsDto;
	}
	
	/**
	 * For adding/Updating/Deleting Client Coordinator
	 * 
	 */
	@RequestMapping(value = "/clientCoordinatorController/saveOrUpdateClientCoordinator", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientCoordinator(@RequestBody ClientCoordinatorsDto clientCoordinatorsDto) {
	
		try {
			logger.info("ClientCoordinatorController -> saveOrUpdateClientCoordinator");
			clientCoordinatorsDto = this.clientCoordinatorsService.saveOrUpdateClientCoordinators(clientCoordinatorsDto);
			return clientCoordinatorsDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientCoordinatorsDto;
	}
	
	public void setClientCoordinatorsService(
			ClientCoordinatorsService clientCoordinatorsService) {
		this.clientCoordinatorsService = clientCoordinatorsService;
	}

	
}
