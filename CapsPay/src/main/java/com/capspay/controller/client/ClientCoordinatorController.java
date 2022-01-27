package com.capspay.controller.client;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.ArrayList;
import java.util.List;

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
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.client.ClientCoordinatorService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.upload.studioplus.StudioPlusUserService;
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
	StudioPlusUserService studioPlusUserService;
	
	@Autowired
	private ClientService clientService;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	Environment environment;
	
	/**
	 * get all Client Coordinator list of client section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientCoordinatorController/getClientCoordinatorList", method = RequestMethod.GET)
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
			clientCoordinatorDto = this.clientCoordinatorService.saveOrUpdateClientCoordinator(clientCoordinatorDto);
			Integer isClientOnboardedToStudioPlus = 0;
			isClientOnboardedToStudioPlus = clientCoordinatorService.checkIsClientOnboardedToStudioPlus(clientCoordinatorDto.getClientId());
			if(isClientOnboardedToStudioPlus != null && isClientOnboardedToStudioPlus.intValue() == 1) {
				List<ProjectDto> projectList = clientService.getOnboardedToStudioPlusProjectsForClient(clientCoordinatorDto.getClientId());
				List<StudioPlusClientCoordinatorDto> coordinatorList = clientCoordinatorService.getStudioPlusClientCoordinatorList(clientCoordinatorDto.getClientCoordinatorId());
				FileDataVO fileDataVO = new FileDataVO();
				fileDataVO.setClientId(clientCoordinatorDto.getClientId());
				fileDataVO.setClientName(clientCoordinatorDto.getClientName());
				String toAddress = EMPTY_STRING;
				String subject = EMPTY_STRING;
				StringBuilder message = new StringBuilder();
				String ccAddress = EMPTY_STRING;
				subject = "Studio+ Foloder Access";

				if(clientCoordinatorDto.getDeleted() == 0) {
					for(ProjectDto project : projectList) {
						fileDataVO.setProjectId(project.getProjectId());
						fileDataVO.setProjectName(project.getProjectName());
						logger.info("Add User Provision to the folder in Studio+");
						studioPlusUserService.addUserToOrgProcess(fileDataVO,coordinatorList);
					}
					message.append("Hi,\n\nYou have granted access to the below client folder and all project folders under this client" );
				}
				if(clientCoordinatorDto.getDeleted() == 1) {
					for(ProjectDto project : projectList) {
						fileDataVO.setProjectId(project.getProjectId());
						fileDataVO.setProjectName(project.getProjectName());
						logger.info("Remove User Provision to the folder in Studio+");
						studioPlusUserService.removeUserToOrgProcess(fileDataVO,coordinatorList);
						subject = "Studio+ Foloder Access Removed";
					}
					message.append("Hi,\n\nStudio+ Foloder Access Removed for below client folder and all project folders under this client" );
				}
				if (environment.getProperty("SKIP_NONPROD_EMAIL") != null
						&& environment.getProperty("NON_PROD_EMAILS") != null
						&& environment.getProperty("SKIP_NONPROD_EMAIL").equalsIgnoreCase("Y")) {
					toAddress = environment.getProperty("NON_PROD_EMAILS");
				}else {
					toAddress=coordinatorList.get(0).getEmail();
				}
				message.append("\nClient: ").append(fileDataVO.getClientName());
				message.append("\n\nThanks\nCapsPay Team");
				emailService.sendEmail(toAddress, ccAddress, subject, message.toString());
			}
			return clientCoordinatorDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * To get the ClientCoordinator combo list for ClientCoordinator page (admin's Client section)
	 */

	@RequestMapping(value = "/clientCoordinatorController/getClientCoordinatorComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() throws Exception {
		logger.info("ClientCoordinatorController -> getClientCoordinatorComboList");
		List<UserClientCoordinatorComboDto> clientCoordinatorComboDtoList = this.clientCoordinatorService.getClientCoordinatorComboList();
		return clientCoordinatorComboDtoList;
	}
	
	@RequestMapping(value = "/clientCoordinatorController/getClientCoordinatorComboWorkList", method = RequestMethod.GET)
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
