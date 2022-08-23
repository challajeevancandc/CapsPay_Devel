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
import com.capspay.dto.client.ClientBankingInformationDto;
import com.capspay.service.client.ClientBankingInformationService;




/**
 * Client Banking Information Controller
 * @author svangara
 *
 */

@RestController
public class ClientBankingInformationController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBankingInformationController.class);
	
	@Autowired
	private ClientBankingInformationService clientBankingInformationService;
	/**
	 * get all Client Banking Information list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientBankingInformationController/getClientBankingInformationList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ClientBankingInformationDto> getClientBankingInformationList(Integer clientId) throws Exception {
		logger.info("ClientBankingInformationController -> getClientBankingInformationList");
		List<ClientBankingInformationDto> clientBankingInformationDtos = null;
		try {
			clientBankingInformationDtos = clientBankingInformationService.getClientBankingInformationList(clientId);
			return clientBankingInformationDtos;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Banking Information
	 * 
	 */
	@RequestMapping(value = "/clientBankingInformationController/saveOrUpdateClientBankingInformation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientBankingInformationDto saveOrUpdateClientBankingInformation(@RequestBody ClientBankingInformationDto clientBankingInformationDto) throws Exception {
		logger.info("ClientBankingInformationController -> saveOrUpdateClientBankingInformation");
		try {
			clientBankingInformationDto = encodeClass(ClientBankingInformationDto.class, clientBankingInformationDto);
			clientBankingInformationDto = this.clientBankingInformationService.saveOrUpdateClientBankingInformation(clientBankingInformationDto);
			return clientBankingInformationDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/clientBankingInformationController/clientACHDebitUpdate", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer clientACHDebitUpdate(@RequestParam Integer clientId, @RequestParam Integer isACHDebitConsolidateToOneTransaction, @RequestParam Integer isACHDebitSpecialRequirements, @RequestParam String achDebitNotes) throws Exception {
		logger.info("clientBankingInformationController -> clientACHDebitUpdate");
		achDebitNotes = escapeHtml(achDebitNotes);
		achDebitNotes = unescapeHtml(achDebitNotes);
		return clientBankingInformationService.clientACHDebitUpdate(clientId, isACHDebitConsolidateToOneTransaction, isACHDebitSpecialRequirements, achDebitNotes);
	}

	public void setClientBankingInformationService(ClientBankingInformationService clientBankingInformationService) {
		this.clientBankingInformationService = clientBankingInformationService;
	}
	
}
