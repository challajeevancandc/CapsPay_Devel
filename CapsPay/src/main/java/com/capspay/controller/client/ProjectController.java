package com.capspay.controller.client;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.ArrayList;
import java.util.List;
import java.util.ResourceBundle;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.quartz.schedule.CreateOrgService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.utils.EmailService;
import com.capspay.utils.ResponseList;

/**
 * Projects - projects Controller
 * 
 * @author svangara
 * 
 */

@RestController
public class ProjectController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectController.class);

	@Autowired
	private ProjectService projectService;	
	
	@Autowired
	CreateOrgService createOrgService;
	
	@Autowired
	Environment environment;
	
	@Autowired
	private ClientService clientService;
	
	@Autowired
	EmailService emailService;
	
	@RequestMapping(value = "/projectController/getProjectHeaderComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectHeaderComboDto> getProjectHeaderComboList(final Integer clientId, final Integer projectId, Integer isClientUser, String projectName) throws Exception {
		logger.info("ProjectController -> getProjectHeaderComboList");
		List<ProjectHeaderComboDto> projectHeaderComboDtoList = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectName = escapeHtml(projectName);
			projectName = unescapeHtml(projectName);
			projectHeaderComboDtoList = projectService.getProjectHeaderComboList(clientId, projectId, isClientUser, projectName);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return projectHeaderComboDtoList;
	}
	
	@RequestMapping(value = "/projectController/getRecentProjectHeaderComboListByClientId", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(Integer clientId) throws Exception {
		logger.info("ProjectController -> getRecentProjectHeaderComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDtoList = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDtoList = projectService.getRecentProjectHeaderComboListByClientId(clientId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return projectHeaderComboDtoList;
	}

	@RequestMapping(value = "/projectController/getCurrentProjectDetailByProjectId", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectHeaderComboDto> getCurrentProjectDetailByProjectId(final Integer projectId) throws Exception {
		logger.info("projectController -> getCurrentProjectDetailByProjectId");
		List<ProjectHeaderComboDto> currentProjectDetailByProjectId = new ArrayList<ProjectHeaderComboDto>();
		try {
			currentProjectDetailByProjectId = projectService.getCurrentProjectDetailByProjectId(projectId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return currentProjectDetailByProjectId;
	}
	
	@RequestMapping(value = "/projectController/getProjectList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<ProjectDto>> getProjectList(@RequestParam Integer clientId, @RequestParam Integer projectId, @RequestParam Integer isExternalUser, @RequestParam Integer page, 
			@RequestParam Integer startIndex, @RequestParam String sortColumn, @RequestParam String sortOrder, String filter) throws Exception {
		logger.info("projectController -> getProjectList");
		List<ProjectDto> projectDtoList = new ArrayList<ProjectDto>();
		Integer totalRecords = 0;
		try {
			sortColumn = escapeHtml(sortColumn);
			sortOrder = escapeHtml(sortOrder);
			filter = escapeHtml(filter);
			filter = unescapeHtml(filter);
			projectDtoList = projectService.getProjectList(clientId, projectId, isExternalUser, page, startIndex, sortColumn, sortOrder, filter);
			ProjectDto projectDto = projectDtoList.get(projectDtoList.size() - 1);
			projectDtoList.remove(projectDtoList.size() - 1);
			totalRecords = projectDto.getOffsetRecordCount();
			ResponseList<List<ProjectDto>> resultProjectList = new ResponseList<List<ProjectDto>>(projectDtoList, totalRecords, true);
			return resultProjectList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 */
	@RequestMapping(value = "/projectController/saveOrUpdateProject", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ProjectDto saveOrUpdateProject(@RequestBody ProjectDto projectDto) throws Exception {
		logger.info("projectController -> saveOrUpdateProject");
		try {
			projectDto = encodeClass(ProjectDto.class, projectDto);
			if(projectDto.getIsLatestContractType()== 1 && !projectDto.getIsAdmin()) {
				Integer isSentToGL = projectService.isSentToGLProject(projectDto.getProjectId(),projectDto.getPrevContractTypeId());
				if(isSentToGL != null && isSentToGL == 1) {
					projectDto.setMessage("Cannot change project type and save Project - Batches are processed and sent to GL");
					projectDto.setUpdateCount(-1);
					return projectDto;
				}
			}
			Integer isNewProject = 0;
			if(projectDto.getProjectId() == null) {
				isNewProject = 1;
			}
			projectDto = projectService.saveOrUpdateProject(projectDto);
			if(projectDto.getIsOnboardedToStudioPlus() == null) {
				projectDto.setIsOnboardedToStudioPlus(0);
			}
			if(environment.getProperty("STUDIO_CLIENT")!= null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
				if((!(projectDto.getIsOnboardedToStudioPlus() == 0 && isNewProject == 1))) {
					try {
						if(projectDto.getDeleted() == 0) {
							projectDto = projectService.createFolderOnStusioPlus(projectDto);
						}
						projectDto=projectService.addUserProvisionToFolders(projectDto);
					}catch (Exception e) {
						String msg = null;
						if(StringUtils.isNotBlank(e.getMessage())) {
							msg = e.getMessage();
						}else if(projectDto.getDeleted() == 0) {
							msg = "Error while creating folder in Studio+ for project/while giving access to the coordinators for project  "+projectDto.getProjectName();
						}else {
							msg = "Error while removing access to the coordinators for project  "+projectDto.getProjectName();
						}
						throw new Exception(msg);
					}
				}
			}else {
				logger.info("Studio Plus Properties are not configured");
			}
			
			return projectDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	private void sendEmailToCoordinators(ProjectDto projectDto) throws Exception {
		List<StudioPlusClientCoordinatorDto> coordinatorList = clientService.getclientCoordinatorList(projectDto.getClientId());
		if(!coordinatorList.isEmpty()) {
			StringBuilder toAddresses = new StringBuilder();
			for(StudioPlusClientCoordinatorDto clientCoordinatorDto : coordinatorList){
				toAddresses.append(clientCoordinatorDto.getEmail()+",");
			}
			toAddresses.deleteCharAt(toAddresses.length() - 1);
			String toAddress = toAddresses.toString();
			String subject = EMPTY_STRING;
			StringBuilder message = new StringBuilder();
			String ccAddress = EMPTY_STRING;
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String serverEnvironment = resource.getString("serverEnvironment");
			String environmentName = "";
			if (!"PROD".equals(serverEnvironment)) {
				environmentName = " in "+serverEnvironment;
			}
			if (environment.getProperty("SKIP_NONPROD_EMAIL") != null
					&& environment.getProperty("NON_PROD_EMAILS") != null
					&& environment.getProperty("SKIP_NONPROD_EMAIL").equalsIgnoreCase("Y")) {
				toAddress = environment.getProperty("NON_PROD_EMAILS");
			} 
			if(projectDto.getIsOnboardedToStudioPlus()!=null && projectDto.getIsOnboardedToStudioPlus()==1) {
				subject = "Studio+ Folder Access"+environmentName;
				message.append("Hi,\n\nYou have granted access to the below project folder under below client folder" );
			}
			else if(projectDto.getIsOnboardedToStudioPlus()!=null && projectDto.getIsOnboardedToStudioPlus()==0) {
				subject = "Studio+ Folder Access Removed"+environmentName;
				message.append("Hi,\n\nStudio+ Folder Access Removed for below project folder under below client folder" );
			}
			message.append("\nClient: ").append(projectDto.getClientName());
			message.append("\nProject: ").append(projectDto.getProjectName());
			message.append("\n\nThanks\nCapsPay Team");
			emailService.sendEmail(toAddress, ccAddress, subject, message.toString());
		}
	}

	@RequestMapping(value = "/projectController/turnOffPmLogOn", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer turnOffPmLogOn(@RequestParam Integer projectId) throws Exception {
		logger.info("projectController -> turnOffPmLogOn");
		try {
			return projectService.turnOffPmLogOn(projectId);
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setProjectService(ProjectService projectService) {
		this.projectService = projectService;
	}

}
