package com.capspay.controller.client;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.ProjectEventProducerFPSProxy;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import javax.annotation.Nullable;

import com.capspay.dto.projects.MporOtApprovalStatusDto;
import com.capspay.dto.projects.ProjectEventDto;
import com.capspay.quartz.schedule.vo.FileDataVO;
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
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.service.projects.BatchService;
import com.capspay.utils.EmailService;
import com.capspay.utils.ResponseList;

import com.capspay.controller.common.CommonController;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.model.client.Client;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.utils.CommonUtil;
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
	Environment environment;
	
	@Autowired
	private ClientService clientService;
	
	@Autowired
	private BatchService batchService;
	
	@Autowired
	EmailService emailService;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

	@Autowired
	CommonController commonController;

	@Autowired
	CommonDao commonDao;

	@Autowired
	ProjectDao projectDao;

	@Autowired(required=true)
	CreateOrgServiceV2 createOrgServiceV2;

	@Autowired
	ProjectEventProducerFPSProxy projectEventProducerFPSProxy;

	@RequestMapping(value = "/projectController/getProjectHeaderComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectHeaderComboDto> getProjectHeaderComboList(final Integer clientId, final Integer projectId, Integer isClientUser, String projectName) throws Exception {
		logger.info("ProjectController -> getProjectHeaderComboList");
		List<ProjectHeaderComboDto> projectHeaderComboDtoList = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectName = escapeHtml(projectName);
			projectName = unescapeHtml(projectName);
			projectHeaderComboDtoList = projectService.getProjectHeaderComboList(clientId, projectId, isClientUser, projectName);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return projectHeaderComboDtoList;
	}
	
	@RequestMapping(value = "/projectController/getRecentProjectHeaderComboListByClientId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(Integer clientId) throws Exception {
		logger.info("ProjectController -> getRecentProjectHeaderComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDtoList = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDtoList = projectService.getRecentProjectHeaderComboListByClientId(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return projectHeaderComboDtoList;
	}

	@RequestMapping(value = "/projectController/getCurrentProjectDetailByProjectId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectHeaderComboDto> getCurrentProjectDetailByProjectId(final Integer projectId) throws Exception {
		logger.info("projectController -> getCurrentProjectDetailByProjectId");
		List<ProjectHeaderComboDto> currentProjectDetailByProjectId = new ArrayList<ProjectHeaderComboDto>();
		try {
			currentProjectDetailByProjectId = projectService.getCurrentProjectDetailByProjectId(projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return currentProjectDetailByProjectId;
	}
	
	@RequestMapping(value = "/projectController/getProjectList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<List<ProjectDto>> getProjectList(@RequestParam Integer clientId, @RequestParam @Nullable  Integer projectId, @RequestParam Integer isExternalUser, @RequestParam Integer page, 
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
			Integer isClientActive = batchService.getClientActiveStatus(projectDto.getProjectId(),projectDto.getClientId());
			if(isClientActive == null || isClientActive == 0) {
				projectDto.setMessage("Client is Inactive.");
				return projectDto;
			}
			projectDto = projectService.saveOrUpdateProject(projectDto);
			if (projectDto.getIsUpdateTimecardsTaxFrequency() == 1) {
				projectService.updateTaxFrequenciesForTimecardsAndBatches(projectDto.getProjectId().longValue(), projectDto.getPayFrequency());
			}
			Integer projectId = projectDto.getProjectId();
			if (projectId != null && projectId > 0) {
				String action = isNewProject == 0 ? projectDto.getDeleted() == 1 ? "Delete" : "Update" : "Add";
				ProjectEventDto projectEventDto = new ProjectEventDto(projectId);
				projectEventProducerFPSProxy.sendEvent(projectEventDto, ActionType.resolve(action));
			}
			if(projectDto.getDeleted() != 1) {
				projectDto = projectService.onboardProjectToStudioPlus(projectDto, isNewProject);
			}
			return projectDto;
		} catch (Exception e) {
			throw e;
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
	@RequestMapping(value = "/projectController/createOrUpdateProjectFMSOrg", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	void createOrUpdateProjectFMSOrg(@RequestParam Integer projectId) throws Exception {
		String jobType="project",paramId=projectId+"",methodName= new Throwable().getStackTrace()[0].getMethodName();
		AuthResponse authResp=commonController.fmsAuthentication(jobType);
		if(authResp==null){
			commonDao.saveAPILog(methodName,paramId, "no auth response found for project "+projectId,"");
			return;
			//throw new Exception("no auth response found for project "+projectId);
		}
		FileDataVO fileDataVO = null;
		fileDataVO=projectDao.getProjectFMSOrgDetailsByProjectId(projectId);
		if(fileDataVO==null) {
			commonDao.saveAPILog(methodName,paramId, "error in getting project details for project "+paramId+" errorMessage " ,"");
			return;
			//throw new Exception("error in getting project details for project "+paramId);
		}
		fileDataVO.setJobType(jobType);
		Integer projectOrgId=fileDataVO.getProjectOrganizationId();
		if(fileDataVO.getIsDeleted()==1 && CommonUtil.nullCheck(projectOrgId)>0){
			createOrgServiceV2.deleteOrganizationsByNameOrgId(fileDataVO.getProjectName(),projectOrgId,authResp.getAccessToken(),paramId,jobType, String.valueOf(String.valueOf(fileDataVO.getCreatedBy())));
			return;
		}
		if(CommonUtil.nullCheck(fileDataVO.getClientOrganizationId())>0) {
			fileDataVO.setIsProjectRequest(true);
		}
		//project create/update org
		try{
			createOrgServiceV2.createOrg(fileDataVO, authResp);
		} catch(Exception e) {
			logger.error("error in creating Org for project " + paramId + " errorMessage " + e.getMessage());
			commonDao.saveAPILog(methodName,paramId, "error in creating Org for project "+paramId+" errorMessage " + e.getMessage(),fileDataVO.getCreatedBy()+"");
		}
	}

	@RequestMapping(value = "/projectController/updateTaxFrequenciesForTimecardsAndBatches", method = RequestMethod.POST,headers = "Accept=application/json")
	void updateTaxFrequenciesForTimecards(Long projectId, String taxFrequency) throws Exception {
		projectService.updateTaxFrequenciesForTimecardsAndBatches(projectId, taxFrequency);
	}

	@RequestMapping(value = "/projectController/getIsStandardTimeData", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer getIsStandardTimeData(@RequestParam Integer clientId) throws Exception {
		logger.info("projectController -> getIsStandardTimeData");
		try {
			return projectService.getIsStandardTimeData(clientId);
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/projectController/isLineProducerAndMpApproved", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	MporOtApprovalStatusDto isLineProducerAndMpApproved(@RequestParam Integer clientId, @RequestParam Integer projectId) throws Exception {
		logger.info("projectController -> isLineProducerAndMpApproved");
		try {
			return projectService.isLineProducerAndMpApproved(clientId, projectId);
		} catch (Exception e) {
			throw e;
		}
	}
}
