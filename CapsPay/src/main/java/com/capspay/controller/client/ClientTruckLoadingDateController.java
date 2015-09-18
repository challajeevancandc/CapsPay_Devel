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

import com.capspay.dto.client.ClientTruckLoadingDateDto;
import com.capspay.service.client.ClientTruckLoadingDateService;




/**
 * Client Truck Loading Date Controller
 * @author svangara
 *
 */

@RestController
public class ClientTruckLoadingDateController {
	private static final Logger logger = LoggerFactory.getLogger(ClientTruckLoadingDateController.class);
	
	@Autowired
	private ClientTruckLoadingDateService clientTruckLoadingDateService;
	/**
	 * get all Client Truck Loading Date list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientTruckLoadingDateController/getClientTruckLoadingDateList", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientTruckLoadingDateDto> getClientTruckLoadingDateList(Long clientId, Integer yearKey) {
		List<ClientTruckLoadingDateDto> clientTruckLoadingDateDtos = null;
		try {
			logger.info("ClientTruckLoadingDateController -> getClientTruckLoadingDateList");
			clientTruckLoadingDateDtos = clientTruckLoadingDateService.getClientTruckLoadingDateList(clientId, yearKey);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientTruckLoadingDateDtos;
	}
	
	/**
	 * For adding/Updating/Deleting Client Truck Loading Date
	 * 
	 */
	@RequestMapping(value = "/clientTruckLoadingDateController/saveOrUpdateClientTruckLoadingDate", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientTruckLoadingDateDto saveOrUpdateClientTruckLoadingDate(@RequestBody ClientTruckLoadingDateDto clientTruckLoadingDateDto) {
		try {
			logger.info("ClientTruckLoadingDateController -> saveOrUpdateClientTruckLoadingDate");
			clientTruckLoadingDateDto = this.clientTruckLoadingDateService.saveOrUpdateClientTruckLoadingDate(clientTruckLoadingDateDto);
			return clientTruckLoadingDateDto;
		} catch (Exception e) {
			e.printStackTrace();
			return clientTruckLoadingDateDto;
		}
	}

	public void setClientTruckLoadingDateService(ClientTruckLoadingDateService clientTruckLoadingDateService) {
		this.clientTruckLoadingDateService = clientTruckLoadingDateService;
	}
	
}
