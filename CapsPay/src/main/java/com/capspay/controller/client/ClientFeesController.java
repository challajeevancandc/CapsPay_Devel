package com.capspay.controller.client;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.model.client.ClientFees;



/**
 * Client Fees Controller
 * @author svangara
 *
 */

@RestController
public class ClientFeesController {
	private static final Logger logger = LoggerFactory.getLogger(ClientFeesController.class);
	
	/**
	 * get all Client Fees list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientFeesController/getClientFeesList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientFees> getClientFeesList(@RequestParam Long clientId) {
		try {
			logger.info("ClientFeesController -> getClientFeesList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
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
