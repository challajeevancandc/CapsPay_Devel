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

import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.service.client.ClientFringeMappingService;



/**
 * Client Fringe Mapping Controller
 * @author svangara
 *
 */

@RestController
public class ClientFringeMappingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFringeMappingController.class);
	
	@Autowired
	private ClientFringeMappingService clientFringeMappingService;
	
	/**
	 * get all Client Fringe Mapping list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientFringeMappingController/getAllClientFringeMappingList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientFringeMappingDto> getAllClientFringeMappingList(@RequestParam Long clientId, @RequestParam Long fringeRuleId) {
		
		List<ClientFringeMappingDto> clientFringeMappingDto = new ArrayList<ClientFringeMappingDto>();
		logger.info("ClientFringeMappingController -> getAllClientFringeMappingList");
		try {
			clientFringeMappingDto = clientFringeMappingService.getAllClientFringeMappingList(clientId, fringeRuleId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientFringeMappingDto;
	}
	
	/**
	 * For adding/Updating/Deleting Client Fringe Mapping
	 * 
	 */
	@RequestMapping(value = "/clientFringeMappingController/saveOrUpdateClientFringeMapping", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientFringeMappingDto saveOrUpdateClientFringeMapping(@RequestBody ClientFringeMappingDto clientFringeMappingDto) {
		try {
			logger.info("ClientFringeMappingController -> saveOrUpdateClientFringeMapping");
			clientFringeMappingDto = clientFringeMappingService.saveOrUpdateClientFringeMapping(clientFringeMappingDto);
			return clientFringeMappingDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientFringeMappingDto;
	}
	@RequestMapping(value = "/clientFringeMappingController/getFringeLineComboListByFringeRule", method = RequestMethod.GET)
	public @ResponseBody
	List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Long fringeRuleId) {
		List<FringeTypeComboDto> fringeLineComboList = new ArrayList<FringeTypeComboDto>();
		try {
			fringeLineComboList = this.clientFringeMappingService.getFringeLineComboListByFringeRule(fringeRuleId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return fringeLineComboList;
	}
}
