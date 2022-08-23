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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ClientGrossCostCodeDto;
import com.capspay.service.client.ClientGrossCostCodeService;


/**
 * Client Gross CostCode Controller
 * @author svangara
 *
 */

@RestController
public class ClientGrossCostCodeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientGrossCostCodeController.class);
	
	@Autowired
	ClientGrossCostCodeService clientGrossCostCodeService;
	
	/**
	 * get all Client Gross CostCode list of client section(admin)
	 */
	@RequestMapping(value = "/clientGrossCostCodeController/getClientGrossCostCodeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientGrossCostCodeDto> getClientGrossCostCodeList(@RequestParam Integer clientId) throws Exception {
		logger.info("ClientGrossCostCodeController -> getClientGrossCostCodeList");
		List<ClientGrossCostCodeDto> clientGrossCostCodeDtoList = new ArrayList<ClientGrossCostCodeDto>();
		try {
			clientGrossCostCodeDtoList = clientGrossCostCodeService.getClientGrossCostCodeList(clientId);
			return clientGrossCostCodeDtoList;
		} catch (Exception e) {
			throw e;
		}
		
	}
	
	/**
	 * For adding/Updating/Deleting Client Gross CostCode
	 */
	@RequestMapping(value = "/clientGrossCostCodeController/saveOrUpdateClientGrossCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientGrossCostCodeDto saveOrUpdateClientGrossCostCode(@RequestBody ClientGrossCostCodeDto clientGrossCostCodeDto) throws Exception {
		logger.info("ClientGrossCostCodeController -> saveOrUpdateClientGrossCostCode");
		try {
			clientGrossCostCodeDto = encodeClass(ClientGrossCostCodeDto.class, clientGrossCostCodeDto);
			clientGrossCostCodeDto = clientGrossCostCodeService.saveOrUpdateClientGrossCostCode(clientGrossCostCodeDto);
			return clientGrossCostCodeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setClientGrossCostCodeService(ClientGrossCostCodeService clientGrossCostCodeService) {
		this.clientGrossCostCodeService = clientGrossCostCodeService;
	}
	
}
