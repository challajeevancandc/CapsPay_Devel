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
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.service.client.ClientService;
import com.capspay.utils.ResponseList;

/**
 * Clients - Clients Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ClientController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ClientController.class);

	@Autowired
	private ClientService clientService;

	/**
	 * To get the Clients combo list for Clients page (admin's
	 * client section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/clientController/clientHeaderComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientHeaderComboDto> getClientHeaderComboList(Long eorId, Long clientId, String clientName) throws Exception {
		logger.info("ClientController -> getClientHeaderComboList");
		return this.clientService.getClientHeaderComboList(eorId, clientId, clientName);
	}
	
//	@RequestMapping(value = "/clientsController/getClientsList", method = RequestMethod.GET)
//	@ResponseBody
//	List<ClientDto> getClientsLists(final Long eorId, final Integer page,
//			Integer startIndex, Integer pageSize, String sortColumn,
//			String sortOrder, final String filterParam) throws Exception {
//		logger.info("ClientController -> getClientsLists");
//		if (pageSize <= 0) {
//			pageSize = 500;
//		}
//		return this.clientService.getClientLists(eorId,  page, startIndex, pageSize, sortColumn, sortOrder, filterParam);
//	}
	@RequestMapping(value = "/clientsController/getClientsList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<ClientDto>> getFeeTypeList(@RequestParam Long eorId,
			@RequestParam Integer page, @RequestParam Integer startIndex,
			@RequestParam Integer pageSize, @RequestParam String sortColumn,
			@RequestParam String sortOrder, String filterParam) {
		try {
			logger.info("ClientController -> getClientsLists");
			List<ClientDto> clientDtoList = this.clientService.getClientLists(eorId, page, startIndex, pageSize, sortColumn, sortOrder, filterParam);
			Long totalRecords = this.clientService.getTotalClients(eorId);
			System.out.println(totalRecords);
			ResponseList<List<ClientDto>> response = new ResponseList<List<ClientDto>>(clientDtoList, totalRecords, true);

			return response;

		} catch (Exception e) {
			return new ResponseList<List<ClientDto>>(null, 0L, false);
		}
	}
	
	// For adding/Updating/Deleting(means just update deleted column) Clients data
	@RequestMapping(value = "/clientsController/saveOrUpdateClients", method = RequestMethod.POST)
	public @ResponseBody
	ClientDto saveOrUpdateClients(@RequestBody ClientDto clientDto)  throws Exception {
		logger.info("clientController -> saveOrUpdateClients");
		return this.clientService.saveOrUpdateClient(clientDto);
	}
	
	@RequestMapping(value = "/clientsController/getCurrentClientDetailByClientId", method = RequestMethod.GET)
	public @ResponseBody
	List<Object[]> getCurrentClientDetailByClientId(final Long clientId) throws Exception {
		logger.info("clientController -> getCurrentClientDetailByClientId");
		return clientService.getCurrentClientDetailByClientId(clientId);
	}

	public void setClientService(ClientService clientService) {
		this.clientService = clientService;
	}
		
}
