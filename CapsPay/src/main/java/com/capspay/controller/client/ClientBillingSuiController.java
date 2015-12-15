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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ClientBillingSuiDto;
import com.capspay.service.client.ClientBillingSuiService;

@RestController
public class ClientBillingSuiController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBillingSuiController.class);
	
	@Autowired
	private ClientBillingSuiService clientBillingSuiService; 
	
	@RequestMapping(value = "/clientBillingSuiController/getClientBillingSuiList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientBillingSuiDto> getClientBillingSuiList(final Integer clientId,final Integer eorId, final Integer year) throws Exception {
		logger.info("ClientBillingSuiController->getClientBillingSuiList");
		List<ClientBillingSuiDto> clientBillingSuiDto = this.clientBillingSuiService.getClientBillingSuiList(clientId, eorId,year);
		return clientBillingSuiDto;
		
	}
	
	/**
	 * this return all Year combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/clientBillingSuiController/getClientBillingSuiYearComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object[]> getClientBillingSuiYearComboList(Integer eorId, String filterParam) throws Exception {
		logger.info("clientBillingSuiController -> getClientBillingSuiYearComboList");
		if (eorId == null || eorId < 1) {
			eorId = 1;
		}
		return this.clientBillingSuiService.getClientBillingSuiYearComboList(eorId, filterParam);
	}
	
	@RequestMapping(value = "/clientBillingSuiController/saveOrUpdateClientBillingSui", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientBillingSuiDto saveOrUpdateClientBillingSui(@RequestBody ClientBillingSuiDto clientBillingSuiDto) throws Exception {
		try {
			logger.info("ClientBillingSuiController -> saveOrUpdateClientBillingSui");
			clientBillingSuiDto = this.clientBillingSuiService.saveOrUpdateClientBillingSui(clientBillingSuiDto);
			return clientBillingSuiDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setClientBillingSuiService(ClientBillingSuiService clientBillingSuiService) {
		this.clientBillingSuiService = clientBillingSuiService;
	}

}
