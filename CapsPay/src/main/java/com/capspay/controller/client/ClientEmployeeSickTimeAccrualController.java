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
import com.capspay.dto.client.ClientEmployeeSickTimeAccrualDto;
import com.capspay.service.client.ClientEmployeeSickTimeAccrualService;

/**
 * Client Employee Sick Time Accrual controller
 * @author svangara
 *
 */
@RestController
public class ClientEmployeeSickTimeAccrualController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientEmployeeSickTimeAccrualController.class);
	
	@Autowired
	private ClientEmployeeSickTimeAccrualService clientEmployeeSickTimeAccrualService;
	
	@RequestMapping(value = "/clientEmployeeSickTimeAccrualController/getClientEmployeeSickTimeAccrualList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientEmployeeSickTimeAccrualDto> getClientEmployeeSickTimeAccrualList(Integer clientId) throws Exception {
		logger.info("ClientEmployeeSickTimeAccrualController -> getClientEmployeeSickTimeAccrualList");
		List<ClientEmployeeSickTimeAccrualDto> clientEmployeeSickTimeAccrualDto = new ArrayList<ClientEmployeeSickTimeAccrualDto>();
		try {
			clientEmployeeSickTimeAccrualDto = clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId);
			return clientEmployeeSickTimeAccrualDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Employee Sick Time Accrual
	 */
	@RequestMapping(value = "/clientEmployeeSickTimeAccrualController/saveOrUpdateClientEmployeeSickTimeAccrual", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientEmployeeSickTimeAccrualDto saveOrUpdateClientEmployeeSickTimeAccrual(@RequestBody ClientEmployeeSickTimeAccrualDto clientEmployeeSickTimeAccrualDto) throws Exception {
		logger.info("ClientEmployeeSickTimeAccrualController -> saveOrUpdateClientEmployeeSickTimeAccrual");
		try {
			clientEmployeeSickTimeAccrualDto = encodeClass(ClientEmployeeSickTimeAccrualDto.class, clientEmployeeSickTimeAccrualDto);
			clientEmployeeSickTimeAccrualDto = this.clientEmployeeSickTimeAccrualService.saveOrUpdateClientEmployeeSickTimeAccrual(clientEmployeeSickTimeAccrualDto);
			return clientEmployeeSickTimeAccrualDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setClientEmployeeSickTimeAccrualService(ClientEmployeeSickTimeAccrualService clientEmployeeSickTimeAccrualService) {
		this.clientEmployeeSickTimeAccrualService = clientEmployeeSickTimeAccrualService;
	}
	
}
