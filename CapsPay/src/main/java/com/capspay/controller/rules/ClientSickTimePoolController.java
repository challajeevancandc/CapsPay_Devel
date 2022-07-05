package com.capspay.controller.rules;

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
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientSickTimePoolComboDto;
import com.capspay.dto.rules.ClientSickTimePoolDto;
import com.capspay.service.rules.ClientSickTimePoolService;

/**
 * 
 * @author svangara
 * 
 */
@RestController
public class ClientSickTimePoolController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ClientSickTimePoolController.class);

	@Autowired
	private ClientSickTimePoolService clientSickTimePoolService;

	@RequestMapping(value = "/clientSickTimePoolController/getClientSickTimePoolList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientSickTimePoolDto> getClientSickTimePoolList(Integer eorId) throws Exception {
		logger.info("ClientSickTimePoolController -> getClientSickTimePoolList");
		List<ClientSickTimePoolDto> clientSickTimePoolList = new ArrayList<ClientSickTimePoolDto>();
		try {
			clientSickTimePoolList = clientSickTimePoolService.getClientSickTimePoolList(eorId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return clientSickTimePoolList;
	}

	@RequestMapping(value = "/clientSickTimePoolController/saveOrUpdateClientSickTimePool", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientSickTimePoolDto saveOrUpdateClientSickTimePool(@RequestBody ClientSickTimePoolDto clientSickTimePoolDto) throws Exception {
		logger.info("ClientSickTimePoolController -> saveOrUpdateClientSickTimePool");
		try {
			clientSickTimePoolDto = encodeClass(ClientSickTimePoolDto.class, clientSickTimePoolDto);
			clientSickTimePoolDto = this.clientSickTimePoolService.saveOrUpdateClientSickTimePool(clientSickTimePoolDto);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return clientSickTimePoolDto;
	}

	@RequestMapping(value = "/clientSickTimePoolController/getSubscribedClientList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientComboDto> getSubscribedClientList(Integer clientSickTimePoolId, Integer eorId) throws Exception {
		logger.info("ClientSickTimePoolController -> getSubscribedAndUnsubscribedClientList");
		return clientSickTimePoolService.getSubscribedClientList(clientSickTimePoolId, eorId);
	}
	
	@RequestMapping(value = "/clientSickTimePoolController/getUnSubscribedClientList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientComboDto> getUnSubscribedClientList(Integer clientSickTimePoolId, Integer eorId) throws Exception {
		logger.info("ClientSickTimePoolController -> getSubscribedAndUnsubscribedClientList");
		return clientSickTimePoolService.getUnSubscribedClientList(clientSickTimePoolId, eorId);
	}

	@RequestMapping(value = "/clientSickTimePoolController/getClientSickTimePoolComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ClientSickTimePoolComboDto> getClientSickTimePoolComboList(Integer eorId) throws Exception {
		logger.info("ClientSickTimePoolController -> getClientSickTimePoolComboList");
		List<ClientSickTimePoolComboDto> clientSickTimePoolComboList = new ArrayList<ClientSickTimePoolComboDto>();
		try {
			clientSickTimePoolComboList = this.clientSickTimePoolService.getClientSickTimePoolComboList(eorId);
		} catch (Exception e) {
			throw e;
		}
		return clientSickTimePoolComboList;
	}

	public void setClientSickTimePoolService(ClientSickTimePoolService clientSickTimePoolService) {
		this.clientSickTimePoolService = clientSickTimePoolService;
	}

}