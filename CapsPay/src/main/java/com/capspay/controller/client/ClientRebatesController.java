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
import com.capspay.dto.client.ClientRebatesDto;
import com.capspay.service.client.ClientRebatesService;

@RestController
public class ClientRebatesController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ClientRebatesController.class);
	
	@Autowired
	ClientRebatesService clientRebatesService;
	
	@RequestMapping(value = "/clientRebatesController/getClientRebatesList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientRebatesDto> getClientRebatesList(Integer clientId) throws Exception {
		logger.info("ClientRebatesController -> getClientRebatesList");
		List<ClientRebatesDto> clientRebatesDto = new ArrayList<ClientRebatesDto>();
		try {
			clientRebatesDto = clientRebatesService.getClientRebatesList(clientId);
			return clientRebatesDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/clientRebatesController/saveOrUpdateClientRebates", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientRebatesDto saveOrUpdateClientRebates(@RequestBody ClientRebatesDto clientRebatesDto) throws Exception {
		logger.info("ClientRebatesController -> saveOrUpdateClientRebates");
		try {
			clientRebatesDto = encodeClass(ClientRebatesDto.class, clientRebatesDto);
			clientRebatesDto = clientRebatesService.saveOrUpdateClientRebates(clientRebatesDto);
			return clientRebatesDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setClientRebatesService(ClientRebatesService clientRebatesService) {
		this.clientRebatesService = clientRebatesService;
	}
	
}
