package com.capspay.controller.setup;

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
import com.capspay.dto.combo.ClientBillingPoolComboDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.setup.ClientBillingPoolDto;
import com.capspay.service.setup.ClientBillingPoolService;

/**
 * 
 * @author svangara
 * 
 */
@RestController
public class ClientBillingPoolController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ClientBillingPoolController.class);

	@Autowired
	private ClientBillingPoolService clientBillingPoolService;

	@RequestMapping(value = "/clientBillingPoolController/getClientBillingPoolList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientBillingPoolDto> getClientBillingPoolList(Integer eorId) throws Exception {
		logger.info("ClientBillingPoolController -> getClientBillingPoolList");
		List<ClientBillingPoolDto> clientBillingPoolList = new ArrayList<ClientBillingPoolDto>();
		try {
			clientBillingPoolList = clientBillingPoolService.getClientBillingPoolList(eorId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return clientBillingPoolList;
	}

	@RequestMapping(value = "/clientBillingPoolController/saveOrUpdateClientBillingPool", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientBillingPoolDto saveOrUpdateClientBillingPool(@RequestBody ClientBillingPoolDto clientBillingPoolDto) throws Exception {
		logger.info("ClientBillingPoolController -> saveOrUpdateClientBillingPool");
		try {
			clientBillingPoolDto = encodeClass(ClientBillingPoolDto.class, clientBillingPoolDto);
			clientBillingPoolDto = this.clientBillingPoolService.saveOrUpdateClientBillingPool(clientBillingPoolDto);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return clientBillingPoolDto;
	}

	@RequestMapping(value = "/clientBillingPoolController/getSubscribedClientList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientComboDto> getSubscribedClientList(Integer clientBillingPoolId, Integer eorId) throws Exception {
		logger.info("ClientBillingPoolController -> getSubscribedAndUnsubscribedClientList");
		return clientBillingPoolService.getSubscribedClientList(clientBillingPoolId, eorId);
	}
	
	@RequestMapping(value = "/clientBillingPoolController/getUnSubscribedClientList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientComboDto> getUnSubscribedClientList(Integer clientBillingPoolId, Integer eorId) throws Exception {
		logger.info("ClientBillingPoolController -> getSubscribedAndUnsubscribedClientList");
		return clientBillingPoolService.getUnSubscribedClientList(clientBillingPoolId, eorId);
	}

	@RequestMapping(value = "/clientBillingPoolController/getClientBillingPoolComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ClientBillingPoolComboDto> getClientBillingPoolComboList(Integer eorId) throws Exception {
		logger.info("ClientBillingPoolController -> getClientBillingPoolComboList");
		List<ClientBillingPoolComboDto> clientBillingPoolComboList = new ArrayList<ClientBillingPoolComboDto>();
		try {
			clientBillingPoolComboList = this.clientBillingPoolService.getClientBillingPoolComboList(eorId);
		} catch (Exception e) {
			throw e;
		}
		return clientBillingPoolComboList;
	}

	public void setClientBillingPoolService(ClientBillingPoolService clientBillingPoolService) {
		this.clientBillingPoolService = clientBillingPoolService;
	}

}
