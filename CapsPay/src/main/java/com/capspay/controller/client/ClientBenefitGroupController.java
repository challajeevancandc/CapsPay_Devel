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

import com.capspay.dto.client.ClientBenefitGroupDto;
import com.capspay.service.client.ClientBenefitGroupService;



/**
 * Client Benefit group controller
 * @author kshahu
 *
 */

@RestController
public class ClientBenefitGroupController {
	private static final Logger logger = LoggerFactory.getLogger(ClientBenefitGroupController.class);
	
	@Autowired
	private ClientBenefitGroupService clientBenefitGroupService;
	
	/**
	 * get all Client Benefit Group list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientBenefitGroupController/getClientBenefitGroupList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientBenefitGroupDto> getClientBenefitGroupList(@RequestParam Long clientId) {
		logger.info("ClientBenefitGroupController -> getClientBenefitGroupList");
		List<ClientBenefitGroupDto> clientBenefitGroupDto = new ArrayList<ClientBenefitGroupDto>();
		try {

			clientBenefitGroupDto = clientBenefitGroupService.getClientBenefitGroupList(clientId);

		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBenefitGroupDto;
	}
	
	/**
	 * For adding/Updating/Deleting Client Benefit Group
	 * 
	 */
	@RequestMapping(value = "/clientBenefitGroupController/saveOrUpdateClientBenefitGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientBenefitGroupDto saveOrUpdateClientBenefitGroup(@RequestBody ClientBenefitGroupDto clientBenefitGroupDto) {
		try {
			logger.info("clientBenefitGroupController -> saveOrUpdateClientBenefitGroup");
			clientBenefitGroupDto = this.clientBenefitGroupService.saveOrUpdateClientBenefitGroup(clientBenefitGroupDto);
			return clientBenefitGroupDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBenefitGroupDto;
	}
}
