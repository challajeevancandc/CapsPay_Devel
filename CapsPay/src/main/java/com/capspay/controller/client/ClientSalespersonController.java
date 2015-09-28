package com.capspay.controller.client;

import java.util.ArrayList;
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
import com.capspay.dto.client.ClientSalesPersonDto;
import com.capspay.service.client.ClientSalesPersonService;



/**
 * Client Salesperson Controller
 * @author svangara
 *
 */

@RestController
public class ClientSalespersonController {
	private static final Logger logger = LoggerFactory.getLogger(ClientSalespersonController.class);
	
	@Autowired
	private ClientSalesPersonService clientSalesPersonService;
	
	/**
	 * get all Client Salesperson list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientSalespersonController/getClientSalespersonList", method = RequestMethod.GET)
	public @ResponseBody List<ClientSalesPersonDto> getClientSalespersonList(@RequestParam Long clientId) {
		List<ClientSalesPersonDto> clientSalesPersonDto = new ArrayList<ClientSalesPersonDto>();
		logger.info("ClientSalespersonController -> getClientSalespersonList");
		try {
		
			clientSalesPersonDto = clientSalesPersonService.getClientSalesPersonList(clientId);
			

		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientSalesPersonDto;
	}
	
	/**
	 * For adding/Updating/Deleting Client Salesperson
	 * 
	 */
	@RequestMapping(value = "/clientSalespersonController/saveOrUpdateClientSalesperson", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody ClientSalesPersonDto saveOrUpdateClientSalesperson(@RequestBody ClientSalesPersonDto clientSalesPersonDto) {
		logger.info("ClientSalespersonController -> saveOrUpdateClientSalesperson");
		
		try {
			
			clientSalesPersonDto = this.clientSalesPersonService.saveOrUpdateClientSalesPerson(clientSalesPersonDto);
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientSalesPersonDto;
	}
}
