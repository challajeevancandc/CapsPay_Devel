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

import com.capspay.dto.client.ClientFeesDto;
import com.capspay.model.client.ClientFees;
import com.capspay.service.client.ClientFeesService;


/**
 * Client Fees Controller
 * @author svangara
 *
 */

@RestController
public class ClientFeesController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFeesController.class);
	
	@Autowired
	public ClientFeesService clientFeesService;
	
	/**
	 * get all Client Fees list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientFeesController/getClientFeesList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientFeesDto> getClientFeesList(@Param("clientId") Long clientId) {
		logger.info("ClientFeesController -> getClientFeesList");
		List<ClientFeesDto> clientFeesDtoList = new ArrayList<ClientFeesDto>();
		try {
			clientFeesDtoList = this.clientFeesService.getClientFeesList(clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientFeesDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 * 
	 */
	@RequestMapping(value = "/clientFeesController/saveOrUpdateClientFees", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientFees saveOrUpdateClientFees(@RequestBody ClientFees clientFees) {
		try {
			logger.info("ClientFeesController -> saveOrUpdateClientFees");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
