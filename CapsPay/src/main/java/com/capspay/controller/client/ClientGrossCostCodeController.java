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

import com.capspay.dto.client.ClientGrossCostCodeDto;
import com.capspay.service.client.ClientGrossCostCodeService;


/**
 * Client Gross CostCode Controller
 * @author svangara
 *
 */

@RestController
public class ClientGrossCostCodeController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientGrossCostCodeController.class);
	
	@Autowired
	ClientGrossCostCodeService clientGrossCostCodeService;
	
	/**
	 * get all Client Gross CostCode list of client section(admin)
	 * 
	 * @return ClientGrossCostCodeDto
	 */

	@RequestMapping(value = "/clientGrossCostCodeController/getClientGrossCostCodeList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientGrossCostCodeDto> getClientGrossCostCodeList(@RequestParam Long clientId) {
		logger.info("ClientGrossCostCodeController -> getClientGrossCostCodeList");
		List<ClientGrossCostCodeDto> clientGrossCostCodeDtoList = new ArrayList<ClientGrossCostCodeDto>();
		try {
			clientGrossCostCodeDtoList = clientGrossCostCodeService.getClientGrossCostCodeList(clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		
		return clientGrossCostCodeDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Client Gross CostCode
	 * 
	 */
	@RequestMapping(value = "/clientGrossCostCodeController/saveOrUpdateClientGrossCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientGrossCostCodeDto saveOrUpdateClientGrossCostCode(@RequestBody ClientGrossCostCodeDto clientGrossCostCodeDto) {
		logger.info("ClientGrossCostCodeController -> saveOrUpdateClientGrossCostCode");
		try {
			clientGrossCostCodeDto = clientGrossCostCodeService.saveOrUpdateClientGrossCostCode(clientGrossCostCodeDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientGrossCostCodeDto;
	}

	public void setClientGrossCostCodeService(ClientGrossCostCodeService clientGrossCostCodeService) {
		this.clientGrossCostCodeService = clientGrossCostCodeService;
	}
	
}
