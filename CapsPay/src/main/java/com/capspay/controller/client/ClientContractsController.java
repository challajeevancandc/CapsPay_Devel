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
import com.capspay.dto.client.ClientContractDto;
import com.capspay.service.client.ClientContractService;
import com.fasterxml.jackson.core.type.TypeReference;

/**
 * Client Contracts Controller
 * @author svangara
 *
 */
@RestController
public class ClientContractsController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientContractsController.class);
	
	@Autowired
	private ClientContractService clientContractService;
	
	/**
	 * get all Client Contracts list of client section(admin)
	 * @return
	 */
	@RequestMapping(value = "/clientContractsController/getClientContractsList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientContractDto> getClientContractsList(final Integer clientId) throws Exception {
		logger.info("ClientContractsController -> getClientContractsList");
		return clientContractService.getClientContractsList(clientId); 
	}
	
	/**
	 * For adding/Updating/Deleting Client Contracts
	 */
	@RequestMapping(value = "/clientContractsController/saveOrUpdateClientContract", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientContractDto saveOrUpdateClientContracts(@RequestBody ClientContractDto clientContractDto) throws Exception {
		logger.info("ClientContractsController -> saveOrUpdateClientContracts");
		clientContractDto = encodeClass(ClientContractDto.class, clientContractDto);
		return clientContractService.saveOrUpdateClientContracts(clientContractDto);
	}
	
	/**
	 * For checking Target Client Contracts
	 */
	@RequestMapping(value = "/clientContractsController/checkTargetClientContracts", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientContractDto checkTargetClientContracts(@RequestBody ClientContractDto clientContractDto) throws Exception {
		logger.info("ClientContractsController -> checkTargetClientContracts");
		clientContractDto = encodeClass(ClientContractDto.class, clientContractDto);
		return clientContractService.checkTargetClientContracts(clientContractDto);
	}
	
	@RequestMapping(value = "/clientContractsController/copyClientContracts", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientContractDto copyClientContracts(@RequestBody ClientContractDto clientContractDto) throws Exception {
		logger.info("ClientContractsController -> copyClientContracts");
		clientContractDto = encodeClass(ClientContractDto.class, clientContractDto);
		return clientContractService.copyClientContracts(clientContractDto);
	}
	@RequestMapping(value = "clientContractsController/deleteclientContracts", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String deleteclientContracts(@RequestBody List<ClientContractDto> clientContractDto)throws Exception{
		logger.info("clientContractsController -> deleteclientContracts");
		clientContractDto = encodeClassList(new TypeReference<List<ClientContractDto>>(){}, clientContractDto);
		String deleteStatus=this.clientContractService.deleteclientContracts(clientContractDto);
		return escapeHtml(deleteStatus);
		
	}

	public void setClientContractService(ClientContractService clientContractService) {
		this.clientContractService = clientContractService;
	}
	
	
}
