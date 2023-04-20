package com.capspay.controller.client;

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
import com.capspay.dto.client.ClientProtocolsDto;
import com.capspay.service.client.ClientProtocolsService;

/**
 * Client Protocols Controller
 * 
 */
@RestController
public class ClientProtocolsController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ClientProtocolsController.class);

	@Autowired
	private ClientProtocolsService clientProtocolsService;
	
	/**
	 * @author vyella
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value = "/clientProtocolController/getClientProtocolList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<ClientProtocolsDto> getReportProtocolDetailList(@RequestParam("clientId") Long clientId) throws Exception {
		logger.info("ClientProtocolsController -> getReportProtocolDetailList");
		return clientProtocolsService.getClientProtocolsDetails(clientId);
	}
	
	@RequestMapping(value = "/clientProtocolsController/saveOrUpdateClientProtocols", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody ClientProtocolsDto saveReportProtocolDetails(@RequestBody ClientProtocolsDto clientProtocolsDto) throws Exception {
		logger.info("ClientProtocolsController -> saveReportProtocolDetailList");
		clientProtocolsDto = encodeClass(ClientProtocolsDto.class, clientProtocolsDto);
		if(clientProtocolsDto.getClientId() == null ) {
			throw new Exception("Client Id can not be null");
		}
		Integer clientProtocolId = clientProtocolsService.getExistingClientProtocol(clientProtocolsDto.getClientId());
		if(clientProtocolId != null) {
			clientProtocolsDto.setClientProtocolId(clientProtocolId);
		}		
		return clientProtocolsService.saveOrUpdateClientProtocols(clientProtocolsDto);
	}	

	public void setClientProtocolsService(ClientProtocolsService clientProtocolsService) {
		this.clientProtocolsService = clientProtocolsService;
	}	

}