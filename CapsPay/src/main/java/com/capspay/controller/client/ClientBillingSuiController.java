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

import com.capspay.dto.client.ClientBillingSuiDto;
import com.capspay.service.client.ClientBillingSuiService;

@RestController
public class ClientBillingSuiController {
	private static final Logger logger = LoggerFactory.getLogger(ClientBillingSuiController.class);
	
	@Autowired
	private ClientBillingSuiService clientBillingSuiService; 
	
	@RequestMapping(value = "/clientBillingSuiController/getClientBillingSuiList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientBillingSuiDto> getClientBillingSuiList(final Long clientId,final Long eorId, final Integer year) {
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
	List<Object[]> getClientBillingSuiYearComboList(Long eorId, String filterParam) {
		logger.info("clientBillingSuiController -> getClientBillingSuiYearComboList");
		
		if(eorId == null || eorId < 1){
			eorId = 1l;
		}
		return this.clientBillingSuiService.getClientBillingSuiYearComboList(eorId, filterParam);
	}
	
	@RequestMapping(value = "/clientBillingSuiController/saveOrUpdateClientBillingSui", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientBillingSuiDto saveOrUpdateClientBillingSui(@RequestBody ClientBillingSuiDto clientBillingSuiDto) {
		try {
			logger.info("ClientBillingSuiController -> saveOrUpdateClientBillingSui");
			clientBillingSuiDto = this.clientBillingSuiService.saveOrUpdateClientBillingSui(clientBillingSuiDto);
			//clientBillingSuiDto.setSuccess(true);
			return clientBillingSuiDto;
		} catch (Exception e) {
			return clientBillingSuiDto;
		}
	}

	public void setClientBillingSuiService(ClientBillingSuiService clientBillingSuiService) {
		this.clientBillingSuiService = clientBillingSuiService;
	}
	
	

}
