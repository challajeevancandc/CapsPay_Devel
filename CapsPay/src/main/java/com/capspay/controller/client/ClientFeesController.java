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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ClientFeesDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.service.client.ClientFeesService;


/**
 * Client Fees Controller
 * @author svangara
 *
 */

@RestController
public class ClientFeesController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFeesController.class);
	
	@Autowired
	public ClientFeesService clientFeesService;
	
	/**
	 * get all Client Fees list of client section(admin)
	 * @return
	 */
	@RequestMapping(value = "/clientFeesController/getClientFeesList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientFeesDto> getClientFeesList(@RequestParam("clientId") Integer clientId) throws Exception {
		logger.info("ClientFeesController -> getClientFeesList");
		List<ClientFeesDto> clientFeesDtoList = new ArrayList<ClientFeesDto>();
		try {
			clientFeesDtoList = this.clientFeesService.getClientFeesList(clientId);
			return clientFeesDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 */
	@RequestMapping(value = "/clientFeesController/saveOrUpdateClientFees", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientFeesDto saveOrUpdateClientFees(@RequestBody ClientFeesDto clientFeesDto) throws Exception {
		logger.info("ClientFeesController -> saveOrUpdateClientFees");
		try {
			clientFeesDto = encodeClass(ClientFeesDto.class, clientFeesDto);
			clientFeesDto = clientFeesService.saveOrUpdateClientFees(clientFeesDto);
			return clientFeesDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setClientFeesService(ClientFeesService clientFeesService) {
		this.clientFeesService = clientFeesService;
	}
	
	
	@RequestMapping(value = "/clientFeesController/getclientDetails", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	ClientFeesDto getclientDetails(final Integer feeTypeId, String effectiveDate, Integer clientId) throws Exception {
		logger.info("ClientFeesController -> getclientDetails");
		try {
			effectiveDate = escapeHtml(effectiveDate);
			return clientFeesService.getclientDetails(feeTypeId, effectiveDate, clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
			
		}
	} 
	
	@RequestMapping(value = "/clientFeesController/getClientFeeEffectiveDateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getClientFeeEffectiveDateList(Integer feeTypeId, Integer clientId) throws Exception {
		logger.info("ClientFeesController -> getClientFeeEffectiveDateList");
		try {
			return clientFeesService.getClientFeeEffectiveDateList(feeTypeId,clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
			}
	}
	
}
