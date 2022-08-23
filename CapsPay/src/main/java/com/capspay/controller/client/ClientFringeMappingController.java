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
import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.service.client.ClientFringeMappingService;



/**
 * Client Fringe Mapping Controller
 * @author svangara
 *
 */

@RestController
public class ClientFringeMappingController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFringeMappingController.class);
	
	@Autowired
	private ClientFringeMappingService clientFringeMappingService;
	
	/**
	 * get all Client Fringe Mapping list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientFringeMappingController/getAllClientFringeMappingList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientFringeMappingDto> getAllClientFringeMappingList(@RequestParam Integer clientId, @RequestParam Integer fringeRuleId) throws Exception {
		logger.info("ClientFringeMappingController -> getAllClientFringeMappingList");
		List<ClientFringeMappingDto> clientFringeMappingDto = new ArrayList<ClientFringeMappingDto>();
		try {
			clientFringeMappingDto = clientFringeMappingService.getAllClientFringeMappingList(clientId, fringeRuleId);
			return clientFringeMappingDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Fringe Mapping
	 * 
	 */
	@RequestMapping(value = "/clientFringeMappingController/saveOrUpdateClientFringeMapping", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientFringeMappingDto saveOrUpdateClientFringeMapping(@RequestBody ClientFringeMappingDto clientFringeMappingDto) throws Exception {
		logger.info("ClientFringeMappingController -> saveOrUpdateClientFringeMapping");
		try {
			clientFringeMappingDto = encodeClass(ClientFringeMappingDto.class, clientFringeMappingDto);
			clientFringeMappingDto = clientFringeMappingService.saveOrUpdateClientFringeMapping(clientFringeMappingDto);
			return clientFringeMappingDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/clientFringeMappingController/getFringeLineComboListByFringeRule", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Integer fringeRuleId) throws Exception  {
		logger.info("ClientFringeMappingController -> getFringeLineComboListByFringeRule");
		return this.clientFringeMappingService.getFringeLineComboListByFringeRule(fringeRuleId);
	}

	public void setClientFringeMappingService(ClientFringeMappingService clientFringeMappingService) {
		this.clientFringeMappingService = clientFringeMappingService;
	}
	
}
