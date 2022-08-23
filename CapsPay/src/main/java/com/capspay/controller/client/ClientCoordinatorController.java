package com.capspay.controller.client;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.ArrayList;
import java.util.List;
import java.util.ResourceBundle;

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
			if(environment.getProperty("STUDIO_CLIENT")!= null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
				Integer isClientOnboardedToStudioPlus = 0;
				isClientOnboardedToStudioPlus = clientCoordinatorService.checkIsClientOnboardedToStudioPlus(clientCoordinatorDto.getClientId());
				if(isClientOnboardedToStudioPlus != null && isClientOnboardedToStudioPlus.intValue() == 1) {
					List<ProjectDto> projectList = clientService.getOnboardedToStudioPlusProjectsForClient(clientCoordinatorDto.getClientId());
					List<StudioPlusClientCoordinatorDto> coordinatorList = clientCoordinatorService.getStudioPlusClientCoordinatorList(clientCoordinatorDto.getSecurityUserId());
					FileDataVO fileDataVO = new FileDataVO();
					fileDataVO.setClientId(clientCoordinatorDto.getClientId());
					fileDataVO.setClientName(clientCoordinatorDto.getClientName());
					String toAddress = EMPTY_STRING;
					String subject = EMPTY_STRING;
					StringBuilder message = new StringBuilder();
					String ccAddress = EMPTY_STRING;
					ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
					String serverEnvironment = resource.getString("serverEnvironment");
					String environmentName = "";
					if (!"PROD".equals(serverEnvironment)) {
						environmentName = " in "+serverEnvironment;
					}
					subject = "Studio+ Folder Access"+environmentName;

					if(clientCoordinatorDto.getDeleted() == 0) {
						int counter = 0;
						for (StudioPlusClientCoordinatorDto coordinator: coordinatorList) {
							for(ProjectDto project : projectList) {
								fileDataVO.setProjectId(project.getProjectId());
								fileDataVO.setProjectName(project.getProjectName());
								AddMemberToOrgResponse addMemberToOrgResponse =  null;
								logger.info("Add User Provision to the folder in Studio+");
								if(counter%30 == 0) {
									fileDataVO.setStudioPlusToken(null);
								}
								try {
									addMemberToOrgResponse = studioPlusUserService.addUserToOrgProcess(fileDataVO,coordinator);
									if(addMemberToOrgResponse == null) {
										throw new Exception("Error while giving access to the folders for client "+clientCoordinatorDto.getClientName());
									}
									clientService.insertStudioPlusUserPermision(fileDataVO,coordinator,clientCoordinatorDto.getUpdateUser(),StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
								}catch (Exception e) {
									logger.error("total projs - "+projectList.size()+" | Counter - "+counter);
									logger.error(e.getMessage());
								}
								
							}
						}
						message.append("Hi,\n\nYou have granted access to the below client folder and all project folders under this client" );
					}
					if(clientCoordinatorDto.getDeleted() == 1) {
						int counter = 0;
						for (StudioPlusClientCoordinatorDto coordinator: coordinatorList) {
							for(ProjectDto project : projectList) {
								counter+=1;
								fileDataVO.setProjectId(project.getProjectId());
								fileDataVO.setProjectName(project.getProjectName());
								RemoveMemberToOrgResponse removeMemberToOrgResponse =  null;;
								logger.info("Remove User Provision to the folder in Studio+");
								if(counter%30 == 0) {
									fileDataVO.setStudioPlusToken(null);
								}
								try {
									removeMemberToOrgResponse = studioPlusUserService.removeUserToOrgProcess(fileDataVO,coordinator);
									if(removeMemberToOrgResponse == null) {
										throw new Exception("Error while removing access to the folders for client "+clientCoordinatorDto.getClientName());
									}
									clientService.updateStudioPlusUserPermision(fileDataVO,coordinator,clientCoordinatorDto.getUpdateUser(),StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
								}catch (Exception e) {
									logger.error("total projs - "+projectList.size()+" | Counter - "+counter);
									logger.error(e.getMessage());
								}
								
							}
						}
						subject = "Studio+ Folder Access Removed"+environmentName;
						message.append("Hi,\n\nStudio+ Folder Access Removed for below client folder and all project folders under this client" );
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
					//emailService.sendEmail(toAddress, ccAddress, subject, message.toString());
				}
			}else {
				logger.info("Studio Plus Properties are not configured");
			}
			clientCoordinatorDto = this.clientCoordinatorService.saveOrUpdateClientCoordinator(clientCoordinatorDto);
			return clientCoordinatorDto;
		} catch (Exception e) {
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
