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
import com.capspay.dto.client.ClientCoiDto;
import com.capspay.service.client.ClientCoiService;

@RestController
public class ClientCoiController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ClientCoiController.class);
	
	@Autowired
	ClientCoiService clientCoiService;
	
	@RequestMapping(value = "/clientCoiController/getClientCOIList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientCoiDto> getClientCOIList(Integer clientId) throws Exception {
		logger.info("ClientCoiController -> getClientCOIList");
		List<ClientCoiDto> clientCoiDto = new ArrayList<ClientCoiDto>();
		try {
			clientCoiDto = clientCoiService.getClientCOIList(clientId);
			return clientCoiDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/clientCoiController/saveOrUpdateClientCOI", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientCoiDto saveOrUpdateClientCOI(@RequestBody ClientCoiDto clientCoiDto) throws Exception {
		logger.info("ClientCoiController -> saveOrUpdateClientCOI");
		try {
			clientCoiDto = encodeClass(ClientCoiDto.class, clientCoiDto);
			clientCoiDto = clientCoiService.saveOrUpdateClientCOI(clientCoiDto);
			return clientCoiDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setClientCoiService(ClientCoiService clientCoiService) {
		this.clientCoiService = clientCoiService;
	}
	
}
