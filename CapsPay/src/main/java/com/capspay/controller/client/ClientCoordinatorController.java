package com.capspay.controller.client;

import java.util.ArrayList;
import java.util.List;

import org.apache.ibatis.annotations.Param;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.service.client.ClientCoordinatorService;



/**
 * Client Coordinator Controller
 * @author svangara
 *
 */

@RestController
public class ClientCoordinatorController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientCoordinatorController.class);
	
	@Autowired
	private ClientCoordinatorService clientCoordinatorService;
	
	/**
	 * get all Client Coordinator list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientCoordinatorController/getClientCoordinatorList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientCoordinatorDto> getClientCoordinatorList(@Param("clientId") Integer clientId) throws Exception {
		logger.info("ClientCoordinatorController -> getClientCoordinatorList");
		List<ClientCoordinatorDto> clientCoordinatorDto = new ArrayList<ClientCoordinatorDto>();
		try {
			clientCoordinatorDto = clientCoordinatorService.getClientCoordinatorList(clientId);
			return clientCoordinatorDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Coordinator
	 * 
	 */
	@RequestMapping(value = "/clientCoordinatorController/saveOrUpdateClientCoordinator", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientCoordinatorDto saveOrUpdateClientCoordinator(@RequestBody ClientCoordinatorDto clientCoordinatorDto) throws Exception {
		logger.info("ClientCoordinatorController -> saveOrUpdateClientCoordinator");
		try {
			clientCoordinatorDto = encodeClass(ClientCoordinatorDto.class, clientCoordinatorDto);
			clientCoordinatorDto = this.clientCoordinatorService.saveOrUpdateClientCoordinator(clientCoordinatorDto);
			return clientCoordinatorDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * To get the ClientCoordinator combo list for ClientCoordinator page (admin's Client section)
	 */

	@RequestMapping(value = "/clientCoordinatorController/getClientCoordinatorComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() throws Exception {
		logger.info("ClientCoordinatorController -> getClientCoordinatorComboList");
		List<UserClientCoordinatorComboDto> clientCoordinatorComboDtoList = this.clientCoordinatorService.getClientCoordinatorComboList();
		return clientCoordinatorComboDtoList;
	}
	
	@RequestMapping(value = "/clientCoordinatorController/getClientCoordinatorComboWorkList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientCoordinatorDto> getClientCoordinatorComboWorkList(final Integer clientId) throws Exception {
		logger.info("ClientCoordinatorController -> getClientCoordinatorComboWorkList");
		List<ClientCoordinatorDto> clientCoordinatorComboDto = new ArrayList<ClientCoordinatorDto>();
		try {
			clientCoordinatorComboDto = clientCoordinatorService.getClientCoordinatorComboWorkList(clientId);
			return clientCoordinatorComboDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setClientCoordinatorService(ClientCoordinatorService clientCoordinatorService) {
		this.clientCoordinatorService = clientCoordinatorService;
	}

	
}
