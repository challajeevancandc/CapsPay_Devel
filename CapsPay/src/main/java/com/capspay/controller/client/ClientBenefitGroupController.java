package com.capspay.controller.client;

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
import com.capspay.dto.client.ClientBenefitGroupDto;
import com.capspay.service.client.ClientBenefitGroupService;

/**
 * Client Benefit group controller
 * @author kshahu
 *
 */
@RestController
public class ClientBenefitGroupController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBenefitGroupController.class);
	
	@Autowired
	private ClientBenefitGroupService clientBenefitGroupService;
	
	/**
	 * get all Client Benefit Group list of client section(admin)
	 * @return
	 */
	@RequestMapping(value = "/clientBenefitGroupController/getClientBenefitGroupList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientBenefitGroupDto> getClientBenefitGroupList(Integer clientId) throws Exception {
		logger.info("ClientBenefitGroupController -> getClientBenefitGroupList");
		List<ClientBenefitGroupDto> clientBenefitGroupDto = new ArrayList<ClientBenefitGroupDto>();
		try {
			clientBenefitGroupDto = clientBenefitGroupService.getClientBenefitGroupList(clientId);
			return clientBenefitGroupDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Benefit Group
	 */
	@RequestMapping(value = "/clientBenefitGroupController/saveOrUpdateClientBenefitGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientBenefitGroupDto saveOrUpdateClientBenefitGroup(@RequestBody ClientBenefitGroupDto clientBenefitGroupDto) throws Exception {
		logger.info("clientBenefitGroupController -> saveOrUpdateClientBenefitGroup");
		try {
			clientBenefitGroupDto = encodeClass(ClientBenefitGroupDto.class, clientBenefitGroupDto);
			clientBenefitGroupDto = this.clientBenefitGroupService.saveOrUpdateClientBenefitGroup(clientBenefitGroupDto);
			return clientBenefitGroupDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setClientBenefitGroupService(ClientBenefitGroupService clientBenefitGroupService) {
		this.clientBenefitGroupService = clientBenefitGroupService;
	}
	
}
