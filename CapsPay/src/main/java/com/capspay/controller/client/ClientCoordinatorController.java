package com.capspay.controller.client;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.ArrayList;
import java.util.List;
import java.util.ResourceBundle;
import java.util.stream.Collectors;

import org.apache.ibatis.annotations.Param;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.dto.security.UserDto;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.client.ClientCoordinatorService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.upload.studioplus.StudioPlusPermisionEnum;
import com.capspay.upload.studioplus.StudioPlusUserService;
import com.capspay.upload.studioplus.vo.AddMemberToOrgResponse;
import com.capspay.upload.studioplus.vo.RemoveMemberToOrgResponse;
import com.capspay.utils.EmailService;



/**
 * Client Coordinator Controller
 * @author svangara
 *
 */

@RestController
public class ClientCoordinatorController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientCoordinatorController.class);
	
	@Autowired
	private ClientCoordinatorService clientCoordinatorService;
	
	@Autowired
	Environment environment;
	
	/**
	 * get all Client Coordinator list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientCoordinatorController/getClientCoordinatorList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientCoordinatorDto> getClientCoordinatorList(@Param("clientId") Integer clientId) throws Exception {
		logger.info("ClientCoordinatorController -> getClientCoordinatorList");
		List<ClientCoordinatorDto> clientCoordinatorDto = new ArrayList<ClientCoordinatorDto>();
		try {
			clientCoordinatorDto = clientCoordinatorService.getClientCoordinatorList(clientId);
			return clientCoordinatorDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Coordinator
	 * 
	 */
	@RequestMapping(value = "/clientCoordinatorController/saveOrUpdateClientCoordinator", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientCoordinatorDto saveOrUpdateClientCoordinator(@RequestBody ClientCoordinatorDto clientCoordinatorDto) throws Exception {
		logger.info("ClientCoordinatorController -> saveOrUpdateClientCoordinator");
		try {
			clientCoordinatorDto = encodeClass(ClientCoordinatorDto.class, clientCoordinatorDto);
			if(clientCoordinatorDto.getIsAddCoordToStudioPlus() != 1) {
				clientCoordinatorDto = this.clientCoordinatorService.saveOrUpdateClientCoordinator(clientCoordinatorDto);
				return clientCoordinatorDto;
			}else {
				if(environment.getProperty("STUDIO_CLIENT")!= null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
					StudioPlusClientCoordinatorDto currentCoordinator = new StudioPlusClientCoordinatorDto();
					UserDto user = clientCoordinatorService.getUserDetailsById(clientCoordinatorDto.getSecurityUserId());
					currentCoordinator.setUserId(user.getSecurityUserId());
					currentCoordinator.setEmail(user.getEmail());
					currentCoordinator.setFirstName(user.getFirstName());
					currentCoordinator.setLastName(user.getLastName());
					if(clientCoordinatorDto.getDeleted()!=null && clientCoordinatorDto.getDeleted()!=1) {
						currentCoordinator.setIsAdd(1);
						currentCoordinator.setIsRemove(0);
					}else {
						currentCoordinator.setIsAdd(0);
						currentCoordinator.setIsRemove(1);
					}
					
					clientCoordinatorDto = clientCoordinatorService.saveOrUpdaeStudioPlusCoordinators(clientCoordinatorDto.getClientId(), clientCoordinatorDto.getClientName(), clientCoordinatorDto.getUpdateUser(), clientCoordinatorDto, currentCoordinator);
				}else {
				logger.debug("Studio Plus Properties are not configured");
				}
				return clientCoordinatorDto;
			}
		}catch (Exception e) {
			throw e;
		}
	}

	
	/**
	 * To get the ClientCoordinator combo list for ClientCoordinator page (admin's Client section)
	 */

	@RequestMapping(value = "/clientCoordinatorController/getClientCoordinatorComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() throws Exception {
		logger.info("ClientCoordinatorController -> getClientCoordinatorComboList");
		List<UserClientCoordinatorComboDto> clientCoordinatorComboDtoList = this.clientCoordinatorService.getClientCoordinatorComboList();
		return clientCoordinatorComboDtoList;
	}
	
	@RequestMapping(value = "/clientCoordinatorController/getClientCoordinatorComboWorkList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientCoordinatorDto> getClientCoordinatorComboWorkList(final Integer eorId) throws Exception {
		logger.info("ClientCoordinatorController -> getClientCoordinatorComboWorkList");
		List<ClientCoordinatorDto> clientCoordinatorComboDto = new ArrayList<ClientCoordinatorDto>();
		try {
			clientCoordinatorComboDto = clientCoordinatorService.getClientCoordinatorComboWorkList(eorId);
			return clientCoordinatorComboDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setClientCoordinatorService(ClientCoordinatorService clientCoordinatorService) {
		this.clientCoordinatorService = clientCoordinatorService;
	}

	
}
