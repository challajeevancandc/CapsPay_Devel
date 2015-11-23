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
import com.capspay.dto.setup.ClientBillingPoolDto;
import com.capspay.service.setup.ClientBillingPoolService;

/**
 * Client Billing Pool Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ClientBillingPoolController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBillingPoolController.class);

	@Autowired
	private ClientBillingPoolService clientBillingPoolService;

	/**
	 * get all Client Billing Pool list of Setup section(admin)
	 * 
	 * @return
	 */
	@RequestMapping(value = "/clientBillingPoolController/getClientBillingPoolList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientBillingPoolDto> getClientBillingPoolList(Long eorId) throws Exception {
		logger.info("ClientBillingPoolController -> getClientBillingPoolList");
		List<ClientBillingPoolDto> clientBillingPoolList = new ArrayList<ClientBillingPoolDto>();
		try {
			clientBillingPoolList = clientBillingPoolService.getClientBillingPoolList(eorId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBillingPoolList;
	}

	/**
	 * For adding/Updating/Deleting Client Billing Pool
	 * 
	 */
	@RequestMapping(value = "/clientBillingPoolController/saveOrUpdateClientBillingPool", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody ClientBillingPoolDto saveOrUpdateClientBillingPool(@RequestBody ClientBillingPoolDto clientBillingPoolDto) throws Exception {
		logger.info("ClientBillingPoolController -> saveOrUpdateClientBillingPool");
		try {
			clientBillingPoolDto = this.clientBillingPoolService.saveOrUpdateClientBillingPool(clientBillingPoolDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBillingPoolDto;
	}
	
	/**
	 * Get subscribed and unsubscribed client list
	 * 
	 */
	@RequestMapping(value = "/clientBillingPoolController/getSubscribedAndUnsubscribedClientList", method = RequestMethod.GET)
	public @ResponseBody ClientBillingPoolDto getSubscribedAndUnsubscribedClientList(Long clientBillingPoolId, Long eorId) throws Exception {
		logger.info("ClientBillingPoolController -> getSubscribedAndUnsubscribedClientList");
		ClientBillingPoolDto clientBillingPoolDto = new ClientBillingPoolDto();
		try {
			//clientBillingPoolDto = this.clientBillingPoolService.getSubscribedAndUnsubscribedClientList(clientBillingPoolDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBillingPoolDto;
	}
	
	@RequestMapping(value = "/clientBillingPoolController/getClientBillingPoolComboList", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientBillingPoolComboDto> getClientBillingPoolComboList(Long eorId) throws Exception {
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
