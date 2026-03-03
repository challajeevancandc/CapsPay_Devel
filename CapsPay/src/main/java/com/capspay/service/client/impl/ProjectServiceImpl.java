package com.capspay.service.client.impl;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.ProjectEventProducerFPSProxy;
import com.capspay.Kafka.service.ProjectLocationEventProducerFPSProxy;
import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dao.setup.ContractDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.security.UserDao;
import com.capspay.dto.client.IpcpProjectDto;
import com.capspay.dto.client.IpcpResponseDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.common.ProjectCoordinatorResponse;
import com.capspay.dto.common.ProjectLocationResponse;
import com.capspay.dto.common.ProjectResponse;
import com.capspay.dto.common.ProjectSettingResponseDto;
import com.capspay.dto.eor.EorRecordDto;
import com.capspay.dto.eor.EorSearchRequestDto;
import com.capspay.dto.projects.*;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserRolesMappingDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.Project;
import com.capspay.model.projects.Batch;
import com.capspay.model.security.User;
import com.capspay.model.security.UserRolesMapping;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.client.ClientCoordinatorService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.BatchService;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.security.UserService;
import com.capspay.service.system.LookupService;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.StudioPlusPermisionEnum;
import com.capspay.upload.studioplus.StudioPlusUserService;
import com.capspay.upload.studioplus.vo.AddMemberToOrgResponse;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.upload.studioplus.vo.RemoveMemberToOrgResponse;
import com.capspay.utils.*;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.entity.StringEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.util.EntityUtils;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import static com.capspay.utils.ApplicationConstants.CapsPayOneSource;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.LongUtils.isNullOrNegative;

@Service(value = "projectService")
@Transactional
public class ProjectServiceImpl extends ConcurrencyControllServiceUtility implements ProjectService {

	private static final Logger logger = LoggerFactory.getLogger(ProjectServiceImpl.class);

	@Autowired
	ProjectDao projectDao;

	@Autowired
	UserService userService;

	@Autowired
	ProjectLocationService projectLocationService;
	
	@Autowired
	StudioPlusOrganizationService studioPlusOrganizationService;
	
	@Autowired
	StudioPlusUserService studioPlusUserService;
	
	@Autowired
	ClientService clientService;
	
	@Autowired
	Environment environment;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	ClientCoordinatorService coordinatorService;
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	ContractDao contractDao;
	
	@Autowired
	BatchService batchService;
	
	@Autowired
	LookupService lookupService;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	UserDao userDao;
	
	@Autowired
	private ProjectService projectService;

	@Autowired
	ClientDao clientDao;

	@Autowired
	ProjectLocationDao projectLocationDao;

	@Autowired
	ProjectLocationEventProducerFPSProxy projectLocationEventProducerFPSProxy;

	@Autowired
	ProjectEventProducerFPSProxy projectEventProducerFPSProxy;

	@Override
	public List<ProjectHeaderComboDto> getProjectHeaderComboList(Integer clientId, Integer projectId, Integer isClientUser, String projectName) throws Exception {
		logger.info("ProjectServiceImpl -> getProjectHeaderComboList");
		try {
			if (projectId == null) {
				projectId = 0;
			}
			if (projectName == null) {
				projectName = "%";
			} else {
				projectName = "%" + projectName.trim() + "%";
			}
			List<ProjectHeaderComboDto> projectHeaderComboDto = projectDao.getProjectHeaderComboList(clientId, projectId, isClientUser, projectName);
			return projectHeaderComboDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(Integer clientId) throws Exception {
		logger.info("ProjectServiceImpl -> getRecentProjectHeaderComboListByClientId");
		try {
			List<ProjectHeaderComboDto> projectHeaderComboDto = projectDao.getRecentProjectHeaderComboListByClientId(clientId);
			return projectHeaderComboDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ProjectHeaderComboDto> getCurrentProjectDetailByProjectId(final Integer projectId) throws Exception {
		logger.info("ProjectServiceImpl -> getCurrentProjectDetailByProjectId");
		try {
			return projectDao.getCurrentProjectDetailByProjectId(projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ProjectDto> getProjectList(Integer clientId, Integer projectId, Integer isExternalUser, Integer page, Integer startIndex, String sortColumn, String sortOrder, String filter) throws Exception {
		logger.info("ProjectServiceImpl -> getProjectList");
		try {
			List<ProjectDto> projectDto = new ArrayList<ProjectDto>();
			if (StringUtils.isNotBlank(filter)) {
				projectId = null;
			}
			
			StringBuilder sortParams = new StringBuilder();
			
			if ("projectName".equalsIgnoreCase(sortColumn)) {
				sortParams.append("projectName ").append(sortOrder);
			} else {
				if ("description".equalsIgnoreCase(sortColumn)) {
					sortParams.append("description ").append(sortOrder);
				} else if ("contractType".equalsIgnoreCase(sortColumn)) {
					sortParams.append("contractType ").append(sortOrder);
				} else if ("isActive".equalsIgnoreCase(sortColumn)) {
					sortParams.append("isActive " ).append(sortOrder);
				} else if ("numberOfBatches".equalsIgnoreCase(sortColumn)) {
					sortParams.append("numberOfBatches " ).append(sortOrder);
				} else if ("contactName".equalsIgnoreCase(sortColumn)) {
					sortParams.append("contactName " ).append(sortOrder);
				} else if ("jobNumber".equalsIgnoreCase(sortColumn)) {
					sortParams.append("jobNumber " ).append(sortOrder);
				} else {
					sortParams.append("projectName " ).append(sortOrder);
				}
			}
			
			StringBuilder filterParams = getFilterParams(filter);
			if (isExternalUser == 0) {
				projectDto = projectDao.getProjectList(clientId, projectId, page, startIndex, sortParams.toString(), filterParams.toString());
			} else {
				projectDto = projectDao.getExternalProjectList(clientId, projectId, page, startIndex, sortParams.toString(), filterParams.toString());
			}
			return projectDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRED, rollbackFor=Exception.class)
	public ProjectDto saveOrUpdateProject(ProjectDto projectDto) throws Exception {
		logger.info("ProjectServiceImpl -> saveOrUpdateProject");
		ObjectMapper mapper = new ObjectMapper();
		String JsonObject=mapper.writeValueAsString(projectDto);
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName,"ProjectPayload", "Project Request :"+JsonObject,null);
		try {
			Project project = new Project();
			boolean projectNameUpdated  = false;
			boolean addProjectCoordinator = false;

			// check for Concurrency Control
			if (projectDto.getProjectId() != null && projectDto.getProjectId() > 0) {
				project = getEntityById(Project.class,projectDto.getProjectId());
			}
			if(projectDto.getIsFMSRequest()!=1) {
			if (projectDto.getProjectId() != null && projectDto.getProjectId() > 0) {
				if(project != null && project.getProjectName() != null && projectDto.getProjectName() != null 
						&& !project.getProjectName().equals(projectDto.getProjectName())) {
					projectNameUpdated = true;
				}
				checkConcurrencyControl(project.getUpdateCount(), projectDto.getUpdateCount());
				}

			}

			if (projectDto.getDeleted() == 1) {
				Integer isFPSProject = projectDao.isFPSProject(projectDto.getProjectId());
				if (isFPSProject != null && isFPSProject.compareTo(1) == 0) {
					throw new Exception("This project was created by FPS, it can be deleted via FPS");
				}
			}

			if(project.getProjectId() == null
					|| projectDto.getProjectOrgId()==null
					||!projectDto.getProjectName().equalsIgnoreCase(project.getProjectName())) {

				projectDto.setIsUpdateFMSOrg(true);
			}
			if(project != null && project.getProjectOrgId()!=null){
				projectDto.setProjectOrgId(project.getProjectOrgId());
			}
			if (projectDto.getStartOfProducersWeek() == null || projectDto.getStartOfProducersWeek().equals(ApplicationConstants.EMPTY_STRING)) {
				projectDto.setStartOfProducersWeek(null);
			}
			if (projectDto.getPrincipalPhotoStartDate() == null || projectDto.getPrincipalPhotoStartDate().equals(ApplicationConstants.EMPTY_STRING)) {
				projectDto.setPrincipalPhotoStartDate(null);
			}
			if (projectDto.getBudgetTypeId() == null || projectDto.getBudgetTypeId() == 0) {
				projectDto.setBudgetTypeId(null);
			}
			if (projectDto.getClientBillingContactId() == null || projectDto.getClientBillingContactId() == 0) {
				projectDto.setClientBillingContactId(null);
			}
			if (projectDto.getClientProductionJobNumberId() == null || projectDto.getClientProductionJobNumberId() == 0) {
				projectDto.setClientProductionJobNumberId(null);
			}
			if (projectDto.getContractTypeId() == null || projectDto.getContractTypeId() == 0) {
				projectDto.setContractTypeId(null);
			}
			if (projectDto.getCostGroupId() == null || projectDto.getCostGroupId() == 0) {
				projectDto.setCostGroupId(null);
			}
			if (projectDto.getDepartmentId() == null || projectDto.getDepartmentId() == 0) {
				projectDto.setDepartmentId(null);
			}
			if (projectDto.getDiskFormatId() == null || projectDto.getDiskFormatId() == 0) {
				projectDto.setDiskFormatId(null);
			}
			if (projectDto.getHireLocationId() == null || projectDto.getHireLocationId() == 0) {
				projectDto.setHireLocationId(null);
			}
			if (projectDto.getProjectCategoryId() == null || projectDto.getProjectCategoryId() == 0) {
				projectDto.setProjectCategoryId(null);
			}
			if (projectDto.getProjectSpecialRuleId() == null || projectDto.getProjectSpecialRuleId() == 0) {
				projectDto.setProjectSpecialRuleId(null);
			}
			if (projectDto.getReportGroupId() == null || projectDto.getReportGroupId() == 0) {
				projectDto.setReportGroupId(null);
			}
			if (projectDto.getWcGroupId() == null || projectDto.getWcGroupId() == 0) {
				projectDto.setWcGroupId(null);
			}
			if (projectDto.getProductLineId() == null || projectDto.getProductLineId() == 0) {
				projectDto.setProductLineId(null);
			}	
			if ("".equals(projectDto.getPayFrequency()) || projectDto.getPayFrequency()==null ) {
							projectDto.setPayFrequency(null);
			}
			if(EMPTY_STRING.equals(CommonUtil.nullCheck(projectDto.getSource()))){
				projectDto.setSource(null);
			}
			if(CommonUtil.nullCheck(projectDto.getTenantId())==0){
				projectDto.setTenantId(null);
			}
			if("".equals(projectDto.getEstimatedWrapDate())) {
				projectDto.setEstimatedWrapDate(null);
			}
			if("".equals(projectDto.getStartDate())){
				projectDto.setStartDate(null);
			}
			if("".equals(projectDto.getProjectEndDate())){
				projectDto.setProjectEndDate(null);
			}
			projectDto.setProjectName(CommonUtil.nullCheck(projectDto.getProjectName()).trim());
			// Checks for dulpicate projects
			boolean duplicateProjectName = false;
			String checkProject = ApplicationConstants.EMPTY_STRING;
			checkProject = projectDao.checkForDuplicateProjectName(projectDto.getClientId(), projectDto.getProjectName(), projectDto.getProjectId());
			if ((checkProject != null) && (checkProject.length() > 0)) {
				duplicateProjectName = true;
			}

			// Checks for duplicate Job Number
			boolean duplicateJobNumber = false;
			String checkJobNumber = ApplicationConstants.EMPTY_STRING;
			boolean isFPSProject = BooleanUtils.toBoolean(projectDao.isFPSProject(projectDto.getProjectId()));
			if(!projectDto.isDuplicateJobNumber()  || isFPSProject) {
			if (projectDto.getJobNumber().trim().length() > 0) {
				checkJobNumber = projectDao.checkForDuplicateJobNumber(projectDto.getClientId(), projectDto.getJobNumber(), projectDto.getProjectId());
				if ((checkJobNumber != null) && (checkJobNumber.length() > 0)) {
					duplicateJobNumber = true;
				}
			}
			}

			if (projectDto.getAmJobNumber() == null) {
				projectDto.setAmJobNumber(0);
			}

			// Save/Update
			if(CommonUtil.nullCheck(projectDto.getExtrasProjectTypeId()) == 0 && CommonUtil.nullCheck(projectDto.getIsExternalUser()) == 1){
				projectDto.setExtrasProjectTypeId(project.getExtrasProjectTypeId());
			}
			if (projectDto.getProjectId() == null || projectDto.getProjectId() <= 0) {
				if(projectDto.getIsTaxIncentiveProject() == null && projectDto.getIsExternalUser() != 1){		
					throw new Exception("Cannot create project - Tax Incentive Project must be choosen");
				}
				if (duplicateProjectName) {
					projectDto.setUpdateCount(-1);
					projectDto.setMessage("Cannot create project - project name has been used on another row.");
					return projectDto;
				} else if (duplicateJobNumber) {
					projectDto.setUpdateCount(-2);
					projectDto.setMessage("Job number cannot be duplicated.");
					return projectDto;
				} else {
					BeanUtils.copyProperties(projectDto, project);
					// save new project
					//project.setIsOnboardedToStudioPlus(projectDao.getIsOnboardedToStudioPlusByClientId(projectDto.getClientId()));
					project.setProjectId(null);
					project.setUpdateCount(0);
					project.setUpdateDatetime(new Date());
					project.setIsPaySheetPerTimecard(CommonUtil.nullCheck(project.getIsPaySheetPerTimecard()));
					whileListProject(projectDto, project);
					project = this.projectDao.saveOrUpdateProject(project);

					if (projectDto.getIsExternalUser().equals(1)) {
						if ((project.getProjectId() != null) && project.getProjectId() > 0 && project.getContactEmail() != null && !project.getContactEmail().isEmpty()) {
							addProjectCoordinator = true;
						}
					}
					BeanUtils.copyProperties(project, projectDto);
				}

			} else {
				// update/delete row
				boolean okToUpdate = true;
				String inUse = ApplicationConstants.EMPTY_STRING;
				if (projectDto.getDeleted() == 1) {
					inUse = projectDao.checkProjectInUse(projectDto.getProjectId());
					if ((inUse == null) || (inUse.length() == 0)) {
						okToUpdate = true;
					} else {
						okToUpdate = false;
						projectDto.setUpdateCount(-3);
						projectDto.setMessage("Cannot delete project - it is in use in batch " + inUse);
						return projectDto;
					}
				}

				if (okToUpdate) {
					if (duplicateProjectName) {
						projectDto.setUpdateCount(-4);
						projectDto.setMessage("Cannot save project - project name has been used on another row.  Change it and try again.");
						return projectDto;
					} else if (duplicateJobNumber && projectDto.getDeleted() != 1 ) {
						projectDto.setUpdateCount(-2);
						projectDto.setMessage("Job number cannot be duplicated.");
						return projectDto;
					} else {
						BeanUtils.copyProperties(projectDto, project);

						project.setUpdateCount(projectDto.getUpdateCount() + 1);
						project.setUpdateDatetime(new Date());
						project.setGarnishmentWorkWeek(CommonUtil.nullCheck(project.getGarnishmentWorkWeek()));
						project.setIsAllowSpecialCharacterTKValues(CommonUtil.nullCheck(project.getIsAllowSpecialCharacterTKValues()));
						project.setIsExcludeFromWCompValidation(CommonUtil.nullCheck(project.getIsExcludeFromWCompValidation()));
						//project.setUpdateCount(CommonUtil.nullCheck(project.getUpdateCount()));
						project.setIsUseFrenchHours(CommonUtil.nullCheck(project.getIsUseFrenchHours()));
						project.setIsAllowWalkingMeals(CommonUtil.nullCheck(project.getIsAllowWalkingMeals()));
						project.setIsOptionToWaiveMP(CommonUtil.nullCheck(project.getIsOptionToWaiveMP()));
						project.setIsWaiveMP(CommonUtil.nullCheck(project.getIsWaiveMP()));
						project.setIsIgnorePremiumOT(CommonUtil.nullCheck(project.getIsIgnorePremiumOT()));
						project.setIsTravelAtOTpremiumRate(CommonUtil.nullCheck(project.getIsTravelAtOTpremiumRate()));
						project.setIsForceZeroScale(CommonUtil.nullCheck(project.getIsForceZeroScale()));
						project.setIsAllowPayBelowScale(CommonUtil.nullCheck(project.getIsAllowPayBelowScale()));
						project.setIsUseCostCodeMapping(CommonUtil.nullCheck(project.getIsUseCostCodeMapping()));
						project.setIsAllowClientUse(CommonUtil.nullCheck(project.getIsAllowClientUse()));
						project.setIsDefaultSUIOnResident(CommonUtil.nullCheck(project.getIsDefaultSUIOnResident()));
						project.setIsDefaultWCOnResident(CommonUtil.nullCheck(project.getIsDefaultWCOnResident()));
						project.setIsNoBillingCutOffs(CommonUtil.nullCheck(project.getIsNoBillingCutOffs()));
						project.setIsSendCheckToClient(CommonUtil.nullCheck(project.getIsSendCheckToClient()));
						project.setIsEmailReportsToClient(CommonUtil.nullCheck(project.getIsEmailReportsToClient()));
						project.setIsActive(CommonUtil.nullCheck(project.getIsActive()));
						project.setIsInternalUse(CommonUtil.nullCheck(project.getIsInternalUse()));
						project.setIsSession(CommonUtil.nullCheck(project.getIsSession()));
						project.setDeleted(CommonUtil.nullCheck(project.getDeleted()));
						project.setUpdateCount(CommonUtil.nullCheck(project.getUpdateCount()));
						project.setIsCFWTExempt(CommonUtil.nullCheck(project.getIsCFWTExempt()));
						project.setIsSickTimeAccrual(CommonUtil.nullCheck(project.getIsSickTimeAccrual()));
						project.setIsPaySheetPerTimecard(CommonUtil.nullCheck(project.getIsPaySheetPerTimecard()));
						whileListProject(projectDto, project);
						project = this.projectDao.saveOrUpdateProject(project);

						BeanUtils.copyProperties(project, projectDto);
						if (projectDto.getDeleted() == 1) {
							userService.deleteProjectUser(projectDto.getProjectId(),projectDto.getUpdateUser());
						}
					}
				}
			}

			if (project.getDeleted() != 1) {
				ProjectLocationDto projectLocationDto = new ProjectLocationDto();
				Boolean update = false;
				// Project Location 1
				if (projectDto.getLocationId1() != null && projectDto.getIsLatestProjectLocation1() == 1) {
					if (projectDto.getProjectLocationId1() == null || projectDto.getProjectLocationId1() <= 0) {
						projectLocationDto.setProjectLocationId(null);
						projectLocationDto.setUpdateCount(0);
					} else {
						projectLocationDto.setProjectLocationId(projectDto.getProjectLocationId1());
						projectLocationDto.setUpdateCount(projectDto.getProjectLocationUpdateCount1());
						update = true;
					}

					projectLocationDto.setProjectId(projectDto.getProjectId());
					projectLocationDto.setLocationId(projectDto.getLocationId1());
					projectLocationDto.setZip(projectDto.getLocationZip1());
					projectLocationDto.setState(projectDto.getLocationState1());
					projectLocationDto.setCountry(projectDto.getLocationCountry1());
					projectLocationDto.setGeocode(projectDto.getLocationGeocode1());
					projectLocationDto.setUpdateUser(projectDto.getUpdateUser());
					projectLocationDto.setUpdateDatetime(new Date());
					projectLocationDto.setDeleted(0);
					projectLocationDto.setIsProjectForm(1);
					projectLocationDto.setSource(projectDto.getSource());
					if (!projectLocationDto.getCountry().equalsIgnoreCase("US")) {
						throw new Exception("Project Location 1 ERROR");
					} else {
						projectLocationDto = projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);

						if (projectLocationDto.getGeocode()!=null && projectLocationDto.getGeocode().isEmpty()) {
							projectDto.setMessage("Project Location 1 ERROR");
							return projectDto;
						} else {
							projectDto.setProjectLocationId1(projectLocationDto.getProjectLocationId());
							projectDto.setProjectLocationUpdateCount1(projectLocationDto.getUpdateCount());
							//ProjectLocation 1 Notification
							String action = update ? projectLocationDto.getDeleted() == 1 ? "Delete" : "Update" : "Add";
							ProjectLocationEventDto projectLocationEventDto = new ProjectLocationEventDto(projectLocationDto.getProjectLocationId());
							projectLocationEventProducerFPSProxy.sendEvent(projectLocationEventDto, ActionType.resolve(action));
						}
					}
				}

				// Project Location 2
				if (projectDto.getLocationId2() != null && projectDto.getIsLatestProjectLocation2() == 1) {
					if (projectDto.getProjectLocationId2() == null || projectDto.getProjectLocationId2() <= 0) {
						projectLocationDto.setProjectLocationId(null);
						projectLocationDto.setUpdateCount(0);
					} else {
						projectLocationDto.setProjectLocationId(projectDto.getProjectLocationId2());
						projectLocationDto.setUpdateCount(projectDto.getProjectLocationUpdateCount2());
						update = true;
					}

					projectLocationDto.setProjectId(projectDto.getProjectId());
					projectLocationDto.setLocationId(projectDto.getLocationId2());
					projectLocationDto.setZip(projectDto.getLocationZip2());
					projectLocationDto.setState(projectDto.getLocationState2());
					projectLocationDto.setCountry(projectDto.getLocationCountry2());
					projectLocationDto.setGeocode(projectDto.getLocationGeocode2());
					projectLocationDto.setUpdateUser(projectDto.getUpdateUser());
					projectLocationDto.setUpdateDatetime(new Date());
					projectLocationDto.setDeleted(0);
					projectLocationDto.setIsProjectForm(2);
					projectLocationDto.setSource(projectDto.getSource());
					if (!projectLocationDto.getCountry().equalsIgnoreCase("US")) {
						throw new Exception("Project Location 2 ERROR");
					} else {
						projectLocationDto  = projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
						if (projectLocationDto.getGeocode()==null || projectLocationDto.getGeocode().isEmpty()) {
							projectDto.setMessage("Project Location 2 ERROR");
							return projectDto;
						} else {
							projectDto.setProjectLocationId2(projectLocationDto.getProjectLocationId());
							projectDto.setProjectLocationUpdateCount2(projectLocationDto.getUpdateCount());
							//ProjectLocation 2 Notification
							String action = update ? projectLocationDto.getDeleted() == 1 ? "Delete" : "Update" : "Add";
							ProjectLocationEventDto projectLocationEventDto = new ProjectLocationEventDto(projectLocationDto.getProjectLocationId());
							projectLocationEventProducerFPSProxy.sendEvent(projectLocationEventDto, ActionType.resolve(action));
						}
					}
				}

				// Project Location 3
				if (projectDto.getLocationId3() != null && projectDto.getIsLatestProjectLocation3() == 1) {
					if (projectDto.getProjectLocationId3() == null || projectDto.getProjectLocationId3() <= 0) {
						projectLocationDto.setProjectLocationId(null);
						projectLocationDto.setUpdateCount(0);
					} else {
						projectLocationDto.setProjectLocationId(projectDto.getProjectLocationId3());
						projectLocationDto.setUpdateCount(projectDto.getProjectLocationUpdateCount3());
						update = true;
					}

					projectLocationDto.setProjectId(projectDto.getProjectId());
					projectLocationDto.setLocationId(projectDto.getLocationId3());
					projectLocationDto.setZip(projectDto.getLocationZip3());
					projectLocationDto.setState(projectDto.getLocationState3());
					projectLocationDto.setCountry(projectDto.getLocationCountry3());
					projectLocationDto.setGeocode(projectDto.getLocationGeocode3());
					projectLocationDto.setUpdateUser(projectDto.getUpdateUser());
					projectLocationDto.setUpdateDatetime(new Date());
					projectLocationDto.setDeleted(0);
					projectLocationDto.setIsProjectForm(3);
					projectLocationDto.setSource(projectDto.getSource());
					if (!projectLocationDto.getCountry().equalsIgnoreCase("US")) {
						throw new Exception("Project Location 3 ERROR");
					} else {
						projectLocationDto = projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);

						if (projectLocationDto.getGeocode()==null || projectLocationDto.getGeocode().isEmpty()) {
							projectDto.setMessage("Project Location 3 ERROR");
							return projectDto;
						} else {
							projectDto.setProjectLocationId3(projectLocationDto.getProjectLocationId());
							projectDto.setProjectLocationUpdateCount3(projectLocationDto.getUpdateCount());
							//ProjectLocation 3 Notification
							String action = update ? projectLocationDto.getDeleted() == 1 ? "Delete" : "Update" : "Add";
							ProjectLocationEventDto projectLocationEventDto = new ProjectLocationEventDto(projectLocationDto.getProjectLocationId());
							projectLocationEventProducerFPSProxy.sendEvent(projectLocationEventDto, ActionType.resolve(action));
						}
					}
				}

				// Project Location 4
				if (projectDto.getLocationId4() != null && projectDto.getIsLatestProjectLocation4() == 1) {
					if (projectDto.getProjectLocationId4() == null || projectDto.getProjectLocationId4() <= 0) {
						projectLocationDto.setProjectLocationId(null);
						projectLocationDto.setUpdateCount(0);
					} else {
						projectLocationDto.setProjectLocationId(projectDto.getProjectLocationId4());
						projectLocationDto.setUpdateCount(projectDto.getProjectLocationUpdateCount4());
						update = true;
					}

					projectLocationDto.setProjectId(projectDto.getProjectId());
					projectLocationDto.setLocationId(projectDto.getLocationId4());
					projectLocationDto.setZip(projectDto.getLocationZip4());
					projectLocationDto.setState(projectDto.getLocationState4());
					projectLocationDto.setCountry(projectDto.getLocationCountry4());
					projectLocationDto.setGeocode(projectDto.getLocationGeocode4());
					projectLocationDto.setUpdateUser(projectDto.getUpdateUser());
					projectLocationDto.setUpdateDatetime(new Date());
					projectLocationDto.setDeleted(0);
					projectLocationDto.setIsProjectForm(4);
					projectLocationDto.setSource(projectDto.getSource());
					if (!projectLocationDto.getCountry().equalsIgnoreCase("US")) {
						throw new Exception("Project Location 4 ERROR");
					} else {
						projectLocationDto = projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
	
						if (projectLocationDto.getGeocode()==null || projectLocationDto.getGeocode().isEmpty()) {
							projectDto.setMessage("Project Location 4 ERROR");
							return projectDto;
						} else {
							projectDto.setProjectLocationId4(projectLocationDto.getProjectLocationId());
							projectDto.setProjectLocationUpdateCount4(projectLocationDto.getUpdateCount());
							//ProjectLocation 4 Notification
							String action = update ? projectLocationDto.getDeleted() == 1 ? "Delete" : "Update" : "Add";
							ProjectLocationEventDto projectLocationEventDto = new ProjectLocationEventDto(projectLocationDto.getProjectLocationId());
							projectLocationEventProducerFPSProxy.sendEvent(projectLocationEventDto, ActionType.resolve(action));
						}
					}
				}

				if(addProjectCoordinator){
					SecurityUserDto securityUserDto = new SecurityUserDto();
					String prefix = projectDto.getUserIdPrefix();
					prefix = prefix.replace(".", ApplicationConstants.EMPTY_STRING);
					prefix = prefix.replace("@", ApplicationConstants.EMPTY_STRING);
					prefix = prefix.replace("-", ApplicationConstants.EMPTY_STRING);
					prefix = prefix.replace("/", ApplicationConstants.EMPTY_STRING);
					prefix = prefix.replace("\\", ApplicationConstants.EMPTY_STRING);
					if (prefix.length() > 8) {
						prefix = prefix.substring(0, 8);
					}
					prefix = prefix + ApplicationConstants.STR_PERIOD;
					securityUserDto.setUserId(prefix + project.getProjectId());
					securityUserDto.setLastName(projectDto.getClientName());
					securityUserDto.setFirstName(projectDto.getProjectName());
					securityUserDto.setEmail(projectDto.getContactEmail());
					securityUserDto.setOfficeId(1);
					securityUserDto.setClientId(projectDto.getClientId());
					securityUserDto.setProjectId(project.getProjectId());
					securityUserDto.setIsActive(1);
					securityUserDto.setPwrdHash(ApplicationConstants.EMPTY_STRING);
					securityUserDto.setIsClientCoordinator(0);
					securityUserDto.setIsSupervisorFlag(0);
					securityUserDto.setSupervisorUserKey(0);
					securityUserDto.setIsEnforcePasswordExpire(0);
					securityUserDto.setUpdateCount(0);
					securityUserDto.setDeleted(0);
					securityUserDto.setUpdateUser(projectDto.getUpdateUser());
					securityUserDto.setIsExternalUser(1);
					List<UserRolesMappingDto> userRolesMappingList = new ArrayList<UserRolesMappingDto>();
					UserRolesMappingDto userRoles = new UserRolesMappingDto();
					userRoles.setSecurityRoleId(7);
					userRoles.setUpdateCount(0);
					userRoles.setUpdateUser(projectDto.getUpdateUser());
					userRolesMappingList.add(userRoles);

					securityUserDto.setUserRolesMappingDtoList(userRolesMappingList);

					userService.saveOrUpdateUserRoles(securityUserDto);
					projectDto.setProjectUserId(securityUserDto.getUserId());
				}

			}

			if(projectNameUpdated) {
				try {
					projectDao.updateStudioPlusOrgStatus(projectDto.getProjectId(), 0);
				} catch (Exception e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
//			BeanUtils.copyProperties(project, projectDto);
			return projectDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	private StringBuilder getFilterParams(String filterParam) {
		
		StringBuilder filterParams = new StringBuilder();
		
		if (filterParam != null && !filterParam.isEmpty()) {
			
			List<Filter> filterList  = JsonUtil.getJsonFilterObject(filterParam);
			
			for (Filter filter : filterList) {
				if ("projectName".equals(filter.getProperty())) {
					filterParams.append(" AND projectName LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("description".equals(filter.getProperty())) {
					filterParams.append(" AND description LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("contractType".equals(filter.getProperty())) {
					filterParams.append(" AND contractType LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("jobNumber".equals(filter.getProperty())) {
					filterParams.append(" AND jobNumber LIKE '%" ).append(filter.getValue()).append("%'");
				}
			}
		} else {
			filterParams.append(EMPTY_STRING);	
		}
		return filterParams;
	}
	
	
	@Override
	public ProjectDto createFolderOnStusioPlus(ProjectDto projectDto, ProjectInfoVO projectInfo, int isNewProject) throws Exception {
		//logger.info("ProjectServiceImpl -> createFolderOnStusioPlus");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		FileDataVO fileDataVO = new FileDataVO();
		fileDataVO.setClientId(projectDto.getClientId());
		fileDataVO.setProjectId(projectDto.getProjectId());
		fileDataVO.setProjectName(projectDto.getProjectName());
		String errorMsg = "";

		if((projectInfo.getIsStudioPlusClientFolderCreated()!=null || projectInfo.getIsEnabledForAutomation() != null) && 
				(projectInfo.getIsStudioPlusClientFolderCreated()>0 || projectInfo.getIsEnabledForAutomation() > 0)) {
			if((isNewProject==1 && projectDto.getIsOnboardedToStudioPlus()==1)  || 
					(projectDto.getIsOnboardedToStudioPlus()==1 && projectInfo.getIsStudioPlusFolderCreated()==0)) {
				
				//logger.info(projectDto.getProjectId()+" - Onboarding to Studio+");
				CreateOrgResponse createOrgResponse = studioPlusOrganizationService.createOrgProcess(fileDataVO);
				if(createOrgResponse.getErrors() == null) {
					projectDao.updateStudioPlusOrgStatus(projectDto.getProjectId(), 1);
					//logger.info(projectDto.getProjectId()+" - Onboarding to Studio+ Successfully");
					commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId()+": project Onboarded to Studio+ Successfully","");

				}else {
					commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +": Error contacting Studio+ for folder creation","");
					errorMsg = errorMsg+"Error contacting Studio+ for folder creation for project ID "+projectDto.getProjectId();
					logger.error(errorMsg);
					for(int i=0;i<createOrgResponse.getErrors().length;i++) {
						logger.error(createOrgResponse.getErrors()[i].getMessage());
					}
					throw new Exception(errorMsg);
				}
			
			}else if (projectDto.getIsOnboardedToStudioPlus()==0 && projectInfo.getIsStudioPlusFolderCreated()==1) {
				projectDao.updateStudioPlusOrgStatus(projectDto.getProjectId(), 0);
			}	
		}else {
			commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +": Client not onboarded on Studio+ ","");
			throw new Exception("Client not onboarded on Studio+");
		}
		
		return projectDto;
	}
	
	@Override
	public Integer turnOffPmLogOn(Integer projectId) {
		return projectDao.turnOffPmLogOn(projectId);
	}

	public void setProjectDao(final ProjectDao projectDao) {
		this.projectDao = projectDao;
	}

	public void setUserService(UserService userService) {
		this.userService = userService;
	}

	public void setProjectLocationService(ProjectLocationService projectLocationService) {
		this.projectLocationService = projectLocationService;
	}

	@Override
	public Integer isSentToGLProject(Integer projectId, Integer prevContractTypeId) throws Exception {
		return projectDao.isSentToGLProject(projectId,prevContractTypeId);
	}

	@Override
	public ProjectDto addUserProvisionToFolders(ProjectDto projectDto) throws Exception {
		List<StudioPlusClientCoordinatorDto> userPermisionList = new ArrayList<StudioPlusClientCoordinatorDto>();
		//logger.info("ProjectServiceImpl -> addUserProvisionToFolders ");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		FileDataVO fileDataVO = new FileDataVO();
		fileDataVO.setClientId(projectDto.getClientId());
		fileDataVO.setProjectId(projectDto.getProjectId());
		fileDataVO.setProjectName(projectDto.getProjectName());
		List<StudioPlusClientCoordinatorDto> coordinatorList = clientService.getclientCoordinatorList(fileDataVO.getClientId());
		List<StudioPlusClientCoordinatorDto> existUserPermisionList = projectDao.getStudioPlusProjectUserPermisionList(projectDto.getClientId(), projectDto.getProjectId());

		userPermisionList = coordinatorList.stream().filter(e -> !existUserPermisionList.contains(e))
				.collect(Collectors.toList());
		if(userPermisionList.isEmpty() && existUserPermisionList.isEmpty()) {
			//logger.info("userPermisionList and existUserPermisionList is empty");
			commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +":userPermisionList and existUserPermisionList is empty","");
			userPermisionList = coordinatorList;
		}
		StringBuilder message = new StringBuilder();
		
		if(projectDto.getIsOnboardedToStudioPlus()!=null && projectDto.getIsOnboardedToStudioPlus() == 1 && projectDto.getDeleted() == 0) {
			AddMemberToOrgResponse addMemberToOrgResponse =  null;
			
			
			for(StudioPlusClientCoordinatorDto coordinator : userPermisionList) {
				//logger.info("Add User Provision to the folder in Studio+");
				addMemberToOrgResponse = studioPlusUserService.addUserToOrgProcess(fileDataVO,coordinator);
				if(addMemberToOrgResponse == null || addMemberToOrgResponse.getErrors() != null){
					message.setLength(0);
					message.append(addMemberToOrgResponse == null ? "Error contacting Studio+. 400 Error."
							: "Error while adding coordinators to folders of the client ".concat(projectDto.getClientName()).concat(" for below reason\n"));
					if(addMemberToOrgResponse!=null && addMemberToOrgResponse.getErrors() != null){
						for(int i=0; i<addMemberToOrgResponse.getErrors().length; i++) {
							message.append("-  ").append(addMemberToOrgResponse.getErrors()[i].getMessage()).append("\n");
						}
					}
					commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +":Error while adding coordinators to the folders for client "+projectDto.getClientName() +" with error messages "+message,"");
					throw new Exception("Error while adding coordinators to the folders for client "+projectDto.getClientName());
				}else {
					clientService.insertStudioPlusUserPermision(fileDataVO,coordinator,projectDto.getUpdateUser(),StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
					commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +":Added User Provision to the folder in Studio+ successfully","");
				}
				coordinator.setIsAdd(1);
				//coordinatorService.sendEmailToCoordinators(coordinator, projectDto.getClientName());
			}
			
		}else if (projectDto.getIsOnboardedToStudioPlus()!=null && 
					(projectDto.getIsOnboardedToStudioPlus() == 0 || 
						(projectDto.getIsOnboardedToStudioPlus()==1 && projectDto.getDeleted() == 1))) {
			
			RemoveMemberToOrgResponse removeMemberToOrgResponse =  null;
			
			for(StudioPlusClientCoordinatorDto coordinator : userPermisionList) {
				//logger.info("Add User Provision to the folder in Studio+");
				removeMemberToOrgResponse = studioPlusUserService.removeUserToOrgProcess(fileDataVO,coordinator);
				if(removeMemberToOrgResponse == null || removeMemberToOrgResponse.getErrors()!=null) {
					message.setLength(0);
					message.append(removeMemberToOrgResponse == null ? "Error contacting Studio+. 400 Error."
							: "Error while removing coordinators from folders of the client ".concat(projectDto.getClientName()).concat(" for below reason \n"));
					if(removeMemberToOrgResponse!=null && removeMemberToOrgResponse.getErrors()!=null) {
						for (int i = 0; i < removeMemberToOrgResponse.getErrors().length; i++) {
							message.append("-  " ).append(removeMemberToOrgResponse.getErrors()[i].getMessage()).append("\n");
						}
					}
					commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +":Error while removing coordinators to the folders for client "+projectDto.getClientName(),"");
					throw new Exception("Error while removing coordinators from the folders for client "+projectDto.getClientName());
				}else {
					clientService.updateStudioPlusUserPermision(fileDataVO,coordinator,projectDto.getUpdateUser(),StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
					commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +":Removed User Provision to the folder in Studio+ successfully","");
				}
				coordinator.setIsRemove(1);
				//coordinatorService.sendEmailToCoordinators(coordinator, projectDto.getClientName());
			}
		}
		
		return projectDto;
	
	}
	
	
	@Override
	public ProjectDto onboardProjectToStudioPlus(ProjectDto projectDto, int isNewProject) throws Exception{
		//logger.info("ProjectServiceImpl -> onboardProjectToStudioPlus for project id : "+projectDto.getProjectId());
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +": onboardProjectToStudioPlus starts","");
				if(environment.getProperty("STUDIO_CLIENT")!= null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
			ProjectInfoVO projectInfo = projectDao.getProjectNameByIdFromXml(projectDto.getProjectId());
			if(projectInfo != null){
				int isProjectOnboardedBefore = projectInfo.getIsStudioPlusFolderCreated();
				if((CommonUtil.nullCheck(projectInfo.getIsStudioPlusClientFolderCreated()) != 0 || CommonUtil.nullCheck(projectInfo.getIsEnabledForAutomation()) != 0) && 
						(CommonUtil.nullCheck(projectInfo.getIsStudioPlusClientFolderCreated()) == 1) || CommonUtil.nullCheck(projectInfo.getIsEnabledForAutomation()) == 1) {
					try {
						if(projectDto.getDeleted() == 0) {
							commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +" :createFolderOnStusioPlus starts","");
							projectDto = createFolderOnStusioPlus(projectDto, projectInfo, isNewProject);
						}
						if((projectDto.getIsOnboardedToStudioPlus() == 1 && isProjectOnboardedBefore == 0) ||
								(projectDto.getIsOnboardedToStudioPlus() == 0 && isProjectOnboardedBefore == 1)) {
							commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +": addUserProvisionToFolders starts","");
							projectDto=addUserProvisionToFolders(projectDto);
						}	
					}catch (Exception e) {
						String msg = null;
						if(StringUtils.isNotBlank(e.getMessage())) {
							msg = e.getMessage();
						}else if(projectDto.getDeleted() == 0) {
							msg = "Error while creating folder in Studio+ for project/while giving access to the coordinators for project  "+projectDto.getProjectName();
						}else {
							msg = "Error while removing access to the coordinators for project  "+projectDto.getProjectName();
						}
						commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +": " +msg,"");
						throw new Exception(msg);
					}
				} else {
					if(projectDto.getIsOnboardedToStudioPlus() == 1 && isProjectOnboardedBefore == 0) {
						commonDao.saveAPILog(methodName, "Studio",projectDto.getProjectId() +" : Client is neither Onboarded to Studio+ nor Enabled for Automation ","");
								throw new Exception("Client is neither Onboarded to Studio+ nor Enabled for Automation for project id : "+projectDto.getProjectId());
					}
				}
			}
			
			/*if(projectInfo != null && !projectDto.getIsDataMigration()) { // Removed sending API as requirement mentioned in CPY-86
				commonDao.saveAPILog(methodName, "Studio", "- Params for White Listing in IPCP for project id " + projectDto.getProjectId()+" ,IsEnabledForAutomation()" +projectInfo.getIsEnabledForAutomation()+" ,IsOnboardedToStudioPlus(): "+projectDto.getIsOnboardedToStudioPlus()+" ,IsWhiteListedInIPCP(): "+projectDto.getIsWhiteListedInIPCP(), projectDto.getUpdateUser() + "");
				if(CommonUtil.nullCheck(projectInfo.getIsEnabledForAutomation()) == 1) {
					if(CommonUtil.nullCheck(projectDto.getIsOnboardedToStudioPlus())==1 
							&& projectDto.getIsWhiteListedInIPCP()!=null && projectDto.getIsWhiteListedInIPCP()==1) {
						logger.info(projectDto.getProjectId()+" - Start White Listing on IPCP for project id : "+projectDto.getProjectId());
						commonDao.saveAPILog(methodName, "Studio", "- Start White Listing on IPCP for project id " + projectDto.getProjectId(), projectDto.getUpdateUser() + "");
						Map<Integer, Integer> assessmentTypeMap=new HashMap<Integer, Integer>();
						assessmentTypeMap.put(1, 4);
						assessmentTypeMap.put(2, 5);
						IpcpResponseDto responseDto=null;
						int assesmentType=projectDto.getIpcpAssessmentType();
						
						IpcpProjectDto ipcpProjectDto=projectDao.getProjectDetailsToOnboard(projectDto.getProjectId());
						if(ipcpProjectDto!=null) {
							ipcpProjectDto.setProjectAssessmentType(assessmentTypeMap.get(projectDto.getIpcpAssessmentType()));

							responseDto = updateOnboardingDetailsToIpcp(ipcpProjectDto);
							commonDao.saveAPILog(methodName, "Studio", "updateOnboardingDetailsToIpcp completed for project id " + projectDto.getProjectId(), projectDto.getUpdateUser() + "");
							logger.info("updateOnboardingDetailsToIpcp completed for project id : " + projectDto.getProjectId());

							ipcpProjectDto.setId(responseDto.getResult().getProjectId());
							ipcpProjectDto.setProjectAssessmentType(assesmentType);

							if (responseDto.getResult().getIsSuccess()) {
								ipcpProjectDto.setId(responseDto.getResult().getProjectId());
								projectDao.saveIpcpOnboardingDetails(ipcpProjectDto);
								logger.info("White Listing on IPCP completed for project id : " + projectDto.getProjectId());
								commonDao.saveAPILog(methodName, "Studio", "White Listing on IPCP completed for project id " + projectDto.getProjectId(), projectDto.getUpdateUser() + "");
							} else {
								if (responseDto != null && responseDto.getResult() != null) {
									logger.info(projectDto.getProjectId() + " failed to onboard to IPCP with status " + responseDto.getResult().getResponseMessage());
									commonDao.saveAPILog(methodName, "Studio", "failed to onboard to IPCP with status"+responseDto.getResult().getResponseMessage()+" for this project id "+ projectDto.getProjectId(), projectDto.getUpdateUser() + "");
								}
								if (!"Project already exists.".equals(responseDto.getResult().getResponseMessage())) {
									logger.info("Error contacting ipcp for whitelisting for project id : " + projectDto.getProjectId());
									commonDao.saveAPILog(methodName, "Studio", "Error contacting ipcp for whitelisting "+responseDto.getResult().getResponseMessage()+" for this project id" + projectDto.getProjectId(), projectDto.getUpdateUser() + "");
								}
							}
						}
					}else{
						commonDao.saveAPILog(methodName, "Studio", "No data found for " + projectDto.getProjectId(), projectDto.getUpdateUser() + "");
					}
				}else {
					if(CommonUtil.nullCheck(projectDto.getIsWhiteListedInIPCP()) == 1 && projectInfo.getIsIpcpFolderCreated() == 0 ) {
						throw new Exception("Client is not Enabled for Automation for project id : "+projectDto.getProjectId());
					}
				}
			}*/
		}else {
			logger.info("Studio Plus Properties are not configured for project id : "+projectDto.getProjectId());
			commonDao.saveAPILog(methodName, "Studio", "Client is not Enabled for Automation for project id " + projectDto.getProjectId(), projectDto.getUpdateUser() + "");
		}
		
		return projectDto;
	}
	
	IpcpResponseDto updateOnboardingDetailsToIpcp(IpcpProjectDto ipcpProjectDto) throws Exception {
		logger.info("ProjectServiceImpl --> sendBatchTimecardsToIpcp - Entered for project id : "+ipcpProjectDto.getProjectNumber());
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		AuthResponse auth = timecardService.authenticate("updateOnboardingDetailsToIpcp");
		String url = environment.getProperty("IPCP_BASE_URL")+URLConstants.UPDATE_PROJECT_WHITELISTING_ON_IPCP; 
		IpcpResponseDto responseDetails=null;
		String jsonStr="";
		ObjectMapper objectMapper=CommonUtil.mapper;
		try {
			CloseableHttpClient client = HttpClients.createDefault();
			HttpPost httpPost = new HttpPost(url);
			//headers.put("Abp.TenantId", environment.getProperty("IPCP_TENANT_ID") );
			httpPost.setHeader("Accept", "*/*");
            httpPost.setHeader("Content-type", "application/json");
			httpPost.addHeader("Authorization", "Bearer " + auth.getAccessToken());
			jsonStr=objectMapper.writeValueAsString(ipcpProjectDto);
			commonDao.saveAPILog(methodName, "updateDetailsToIpcp","payload:"+ipcpProjectDto.getProjectNumber()+": "+jsonStr, null);
			JSONObject jsonObj = new JSONObject();
			jsonObj.put("projectDto", new JSONObject(jsonStr));
            httpPost.setEntity(new StringEntity(jsonObj.toString()));
			//System.out.println(jsonObj.toString());
            CloseableHttpResponse response = client.execute(httpPost);			
			commonDao.saveAPILog(methodName, "updateDetailsToIpcp","Response Status for Project- "+ipcpProjectDto.getProjectNumber()+": "+response.getStatusLine().getStatusCode(), null);
			//responseDetails.setResponse(response);
			if(response.getStatusLine().getStatusCode() == 200) {
				commonDao.saveAPILog(methodName, "updateDetailsToIpcp","Inside if block after success for project id"+ipcpProjectDto.getProjectNumber(), null);
				if(response.getEntity()!=null) {
					commonDao.saveAPILog(methodName, "updateDetailsToIpcp","entity is not null and ready to for project id"+ipcpProjectDto.getProjectNumber(), null);
					objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
					commonDao.saveAPILog(methodName, "updateDetailsToIpcp"," DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES for project id"+ipcpProjectDto.getProjectNumber(), null);
					responseDetails=objectMapper.readValue(EntityUtils.toString(response.getEntity()), IpcpResponseDto.class);
					commonDao.saveAPILog(methodName, "updateDetailsToIpcp","responseDetails after reading values "+objectMapper.writeValueAsString(responseDetails)+" project id"+ipcpProjectDto.getProjectNumber(), null);
				}
				commonDao.saveAPILog(methodName, "updateDetailsToIpcp","Sending response details "+objectMapper.writeValueAsString(responseDetails)+" project id"+ipcpProjectDto.getProjectNumber(), null);
				return responseDetails;
			} else {
				commonDao.saveAPILog(methodName, "updateDetailsToIpcp","Inside else block after faliure for project id"+ipcpProjectDto.getProjectNumber(), null);
				throw new Exception(response.getStatusLine().getStatusCode()+"|"+response.getStatusLine().getReasonPhrase());
			}
		} catch (Exception e) {
			commonDao.saveAPILog("getPreSignedURLByFileID", "updateDetailsToIpcp-Exception", "Error occurred for project:" +ipcpProjectDto.getProjectNumber()+": updateOnboardingDetailsToIpcp :"+ ExceptionUtils.getStackTrace(e),"");
			logger.info("Error occurred in API : updateOnboardingDetailsToIpcp for project id : "+ipcpProjectDto.getProjectNumber() +"\n"+ e.getMessage());

			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "+ e.getStackTrace()[1].getMethodName()+" for project id : "+ipcpProjectDto.getProjectNumber()  + " :\n" + e.getMessage());

			throw e;
		}
	}

	@Override
	public String projectValidations(ProjectDto projectDto) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			String message = ApplicationConstants.EMPTY_STRING;
			Integer activeProjectAvaliable = 0;
			Integer inactiveProjectAvaliable = 0;
			if ("".equals(CommonUtil.nullCheck(projectDto.getIsActive() + ""))) {
				projectDto.setIsActive(1);
			}
			Map<String, Object> projectDetails = new HashMap<String, Object>();
			Integer isActive = null;
			projectDto.setJobNumber(CommonUtil.nullCheck(projectDto.getJobNumber()));
			//project deactivation
			if (CommonUtil.nullCheck(projectDto.getProjectId()) != 0 && projectDto.getIsActive() == 0) {
				projectDetails = projectDao.checkProjectId(projectDto.getProjectId());
				if(projectDetails!=null) {
					isActive = (Integer) projectDetails.get("isActive");
				}
				if (CommonUtil.nullCheck(isActive) > 0) {
					projectDao.updateProject(projectDto.getProjectId(), projectDto.getIsActive(), projectDto.getUpdateUser());
					return message = "Deactivated";
				} else {
					return message = "Invalid Project";
				}
			}
			//project reactivation
			if (CommonUtil.nullCheck(projectDto.getProjectId()) != 0 && projectDto.getIsActive() == 1) {
				if (CommonUtil.nullCheck(isActive) > 0) {
					projectDao.updateProject(projectDto.getProjectId(), projectDto.getIsActive(), projectDto.getUpdateUser());
					return message = "Reactivated";
				}
			}
			//estimate wrap date validation
			if (projectDto.getEstimatedWrapDate()!=null) {
				try {
				String date=DateUtil.getFormatDate(DateUtil.parseDate(projectDto.getEstimatedWrapDate()));
				if(!date.equals(projectDto.getEstimatedWrapDate())){
					message += message.length() > 0 ? " | " :  " Invalid Estimated Wrap Date format";
					return message;
				}
				} catch (Exception e) {
					message += message.length() > 0 ? " | " :  " Invalid Estimated Wrap Date format";
					return message;
				}

			}
			if (projectDto.getStartDate()!=null) {
				try {
					String date=DateUtil.getFormatDate(DateUtil.parseDate(projectDto.getStartDate()));
					if(!date.equals(projectDto.getStartDate())){
						message += message.length() > 0 ? " | " :  " Invalid Start Date format";
						return message;
					}
				} catch (Exception e) {
					message += message.length() > 0 ? " | " :  " Invalid Start Date format";
					return message;
				}

			}
			if (projectDto.getProjectId() == null && projectDto.getIsActive() == 0) {
				message += message.length() > 0 ? " | " : "" + "Can not create Inactive Project";
			}
			if ((CommonUtil.nullCheck(projectDto.getClientId()) == 0 && CommonUtil.nullCheck(projectDto.getProjectId()) != 0)) {
				message += message.length() > 0 ? " | " : "" + CommonUtil.invalidParams.getMessage();
			}
			if (StringUtils.isNotBlank(projectDto.getDescription()) && CommonUtil.nullCheck(projectDto.getDescription().length()) > 255) {
				message += message.length() > 0 ? " | " : "" + "Description can not exceed 255 characters.";
			}
			if (CommonUtil.nullCheck(projectDto.getProjectName()).isEmpty()) {
				message += message.length() > 0 ? " | " : "" + CommonUtil.invalidParams.getMessage();
			} else if (projectDto.getProjectName().length() >= 46) {
				message += message.length() > 0 ? " | " : "" + "Project name can not exceed 45 characters.";
			}
			if (projectDto.getJobNumber().length() >= 21) {
				message += message.length() > 0 ? " | " : "" + "Job Number can not exceed 20 characters.";
			} else if (!Pattern.matches(ApplicationConstants.job_Num_REGEX, CommonUtil.nullCheck(projectDto.getJobNumber().trim()))) {
				message += message.length() > 0 ? " | " : "" + "Job Number can not accept these special characters ,[]{}+=@$*!#%^*()?/|><~`";
			}
			if (projectDto.getIsTaxIncentiveProject() == null) {
				message += message.length() > 0 ? " | " : "" + CommonUtil.invalidParams.getMessage();
			}
			Integer contractTypeExist = contractDao.validateContractTypeId(projectDto.getClientId(), projectDto.getContractTypeId(), projectDto.getProjectId());
			if (CommonUtil.nullCheck(projectDto.getContractTypeId()) == 0 || CommonUtil.nullCheck(contractTypeExist) == 0) {
				message += message.length() > 0 ? " | " : "" + "Invalid Contract Type.";
			}
			if (CommonUtil.nullCheck(projectDto.getProjectId()) != 0) {
				Integer contractTypeId = projectDao.getIsLatestContractType(projectDto.getProjectId());
				if (CommonUtil.nullCheck(projectDto.getContractTypeId()) != contractTypeId) {
					projectDto.setPrevContractTypeId(contractTypeId);
					projectDto.setIsLatestContractType(1);
				} else {
					projectDto.setIsLatestContractType(0);
				}
			} else {
				projectDto.setIsLatestContractType(0);
			}
			if (projectDto.getIsLatestContractType() == 1) {
				Integer isSentToGL = projectService.isSentToGLProject(projectDto.getProjectId(), projectDto.getPrevContractTypeId());
				if (isSentToGL != null && isSentToGL == 1) {
					message = "Cannot change project type and save Project - Batches are processed and sent to GL";
					return message;
				}
			}

			Integer isClientAvaliable = projectDao.checkClientId(projectDto.getClientId());
			if (CommonUtil.nullCheck(isClientAvaliable) != 1 && CommonUtil.nullCheck(projectDto.getProjectId()) == 0) {
				message = "Invalid Client";
				return message;
			}

			Integer isClientActive = batchService.getClientActiveStatus(projectDto.getProjectId(), projectDto.getClientId());
			if (isClientActive == null || isClientActive == 0) {
				message = "Client is Inactive.";
				return message;
			}

            if (!CapsPayOneSource.equalsIgnoreCase(projectDto.getSource())) {
                if (projectDto.getProjectLocationList() == null || projectDto.getProjectLocationList().isEmpty()) {
                    message = "Found empty Project Location request";
                    return message;
                }

                if (projectDto.getProjectLocationList().size() > 4) {
                    message = "Only 4 Project Locations are allowed.";
                    return message;
                }
            }

			if (CommonUtil.nullCheck(projectDto.getIsExternalUser()) == 1) {
				if(!projectDto.getIsDataMigration()){
					if (CommonUtil.nullCheck(projectDto.getProjectId()) == 0 && (projectDto.getProjectCoordinatorList() == null || projectDto.getProjectCoordinatorList().isEmpty())) {
						message = "Found empty Project Coordinators request";
						return message;
					} else if ((projectDto.getProjectCoordinatorList() != null
							&& !projectDto.getProjectCoordinatorList().isEmpty()) && projectDto.getProjectCoordinatorList().size() > 2) {
						message = "Only 2 Project Coordinators are allowed.";
						return message;
					}
				}
			} else {
				List<LookupComboDto> lookUpList = lookupService.getLookUpTableForProject(projectDto.getClientId(), projectDto.getEorId(), projectDto.getContractTypeId());

				if (projectDto.getTrackingKeySetId() == null || projectDto.getTrackingKeySetId() == 0) {
					message = CommonUtil.invalidParams.getMessage();
					return message;
				} else {

					List<LookupComboDto> trackingKeyLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getTrackingKeySetId())
							&& e.getLookupName().equalsIgnoreCase("TRACKING_KEY")).collect(Collectors.toList());
					if (trackingKeyLookUpList.isEmpty()) {
						message = "Invalid Tracking Key Set";
						return message;
					}
				}

				if (projectDto.getReportGroupId() == null || projectDto.getReportGroupId() == 0) {
					message = CommonUtil.invalidParams.getMessage();
					return message;
				} else {
					List<LookupComboDto> reportGroupLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getReportGroupId())
							&& e.getLookupName().equalsIgnoreCase("REPORT_GROUP")).collect(Collectors.toList());
					if (reportGroupLookUpList.isEmpty()) {
						message = "Invalid Report Group";
						return message;
					}
				}

				if (projectDto.getDepartmentId() == null || projectDto.getDepartmentId() == 0) {
					message = CommonUtil.invalidParams.getMessage();
					return message;
				} else {
					List<LookupComboDto> departmentLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getDepartmentId())
							&& e.getLookupName().equalsIgnoreCase("AM_DEPARTMENT")).collect(Collectors.toList());
					if (departmentLookUpList.isEmpty()) {
						message = "Invalid Department";
						return message;
					}
				}

				if (projectDto.getBudgetTypeId() != null) {
					//check correct id
					List<LookupComboDto> budgetTypeLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getBudgetTypeId())
							&& e.getLookupName().equalsIgnoreCase("BUDGET")).collect(Collectors.toList());
					if (budgetTypeLookUpList.isEmpty()) {
						message = "Invalid Budget Type";
						return message;
					}
				}
				if (projectDto.getWcGroupId() != null) {
					//check correct id
					List<LookupComboDto> wcGroupLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getWcGroupId())
							&& e.getLookupName().equalsIgnoreCase("WC_GROUP")).collect(Collectors.toList());
					if (wcGroupLookUpList.isEmpty()) {
						message = "Invalid WC Group";
						return message;
					}
				}
				if (projectDto.getClientProductionJobNumberId() != null) {
					//check correct id
					List<LookupComboDto> clientProductionJobNumberIdLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getClientProductionJobNumberId())
							&& e.getLookupName().equalsIgnoreCase("WC_GROUP")).collect(Collectors.toList());
					if (clientProductionJobNumberIdLookUpList.isEmpty()) {
						message = "Invalid Client Production Job Number";
						return message;
					}
				}
				if (projectDto.getProjectCategoryId() != null) {
					//check correct id
					List<LookupComboDto> projectCategoryLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getProjectCategoryId())
							&& e.getLookupName().equalsIgnoreCase("PROJECT_CATEGORY")).collect(Collectors.toList());
					if (projectCategoryLookUpList.isEmpty()) {
						message = "Invalid Project Category";
						return message;
					}
				}
				if (projectDto.getHireLocationId() != null) {
					//check correct id
					List<LookupComboDto> hireLocationLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getHireLocationId())
							&& e.getLookupName().equalsIgnoreCase("HIRE_LOCATION")).collect(Collectors.toList());
					if (hireLocationLookUpList.isEmpty()) {
						message = "Invalid Hire Location";
						return message;
					}
				}
				if (!"".equals(CommonUtil.nullCheck(projectDto.getCreditTerms()))) {
					//check correct Name
					List<LookupComboDto> creditTermsLookUpList = lookUpList.stream().filter(e -> e.getValue().equals(projectDto.getCreditTerms())
							&& e.getLookupName().equalsIgnoreCase("CLIENT_PAYMENT_TERMS")).collect(Collectors.toList());
					if (creditTermsLookUpList.isEmpty()) {
						message = "Invalid Credit Terms";
						return message;
					}
				}
				if (!"".equals(CommonUtil.nullCheck(projectDto.getDefaultWorkZone()))) {
					//check correct Name
					List<LookupComboDto> defaultWorkZoneLookUpList = lookUpList.stream().filter(e -> e.getValue().equals(projectDto.getDefaultWorkZone())
							&& e.getLookupName().equalsIgnoreCase("DEFAULT_WORK_ZONE")).collect(Collectors.toList());
					if (defaultWorkZoneLookUpList.isEmpty()) {
						message = "Invalid Default Work Zone";
						return message;
					}
				}
				if (projectDto.getCostGroupId() != null) {
					//check correct id
					List<LookupComboDto> CostGroupLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getCostGroupId())
							&& e.getLookupName().equalsIgnoreCase("COST_GROUP")).collect(Collectors.toList());
					if (CostGroupLookUpList.isEmpty()) {
						message = "Invalid Cost Group";
						return message;
					}
				}
				if (projectDto.getProjectSpecialRuleId() != null) {
					//check correct id
					List<LookupComboDto> projectSpecialRuleLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getProjectSpecialRuleId())
							&& e.getLookupName().equalsIgnoreCase("PROJECT_SPECIAL_RULE")).collect(Collectors.toList());
					if (projectSpecialRuleLookUpList.isEmpty()) {
						message = "Invalid Project Special Rule";
						return message;
					}
				}
				if (projectDto.getDiskFormatId() != null) {
					//check correct id
					List<LookupComboDto> diskFormatLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getDiskFormatId())
							&& e.getLookupName().equalsIgnoreCase("DISK_FORMAT")).collect(Collectors.toList());
					if (diskFormatLookUpList.isEmpty()) {
						message = "Invalid Disk Format";
						return message;
					}
				}
				if (projectDto.getProductLineId() != null) {
					//check correct id
					List<LookupComboDto> productLineLookUpList = lookUpList.stream().filter(e -> e.getLookupId().equals(projectDto.getProductLineId())
							&& e.getLookupName().equalsIgnoreCase("PRODUCT_LINE")).collect(Collectors.toList());
					if (productLineLookUpList.isEmpty()) {
						message = "Invalid Product Line";
						return message;
					}
				}
				if (projectDto.getGarnishmentWorkWeek() != null) {
					//check correct id
					if (projectDto.getGarnishmentWorkWeek() < 0 || projectDto.getGarnishmentWorkWeek() >= 8) {
						message = "Invalid Garnishment Work Week";
						return message;
					}
				}
				if (projectDto.getIpcpAssessmentType() != null) {
					//check correct id
					if (CommonUtil.nullCheck(projectDto.getIpcpAssessmentType()) != 1 && CommonUtil.nullCheck(projectDto.getIpcpAssessmentType()) != 2) {
						message = "Invalid IPCP Assessment Type";
						return message;
					}
				}
				if (projectDto.getExtrasProjectTypeId() != null) {
					//check correct id
					if (projectDto.getExtrasProjectTypeId() <= 0 || projectDto.getExtrasProjectTypeId() > 6) {
						message = "Invalid Extras Project Type";
						return message;
					}
				}
				if(CommonUtil.nullCheck(projectDto.getContractTypeId()) == ApplicationConstants.EXTRAS_CONTRACT_TYPE_ID && CommonUtil.nullCheck(projectDto.getExtrasProjectTypeId()) == 0 ){
					throw new Exception("Extras Project Type is mandatory for Extras Contract Type");
				}
			}
			return message;
		} catch (Exception e) {
			throw new Exception(e.getMessage());
		}
	}

	@Override
	public List<ProjectCoordinatorResponse> saveOrUpdateProjectUser(List<SecurityUserDto> projectCoordinatorList) throws Exception {
		logger.info("ProjectServiceImpl --> saveOrUpdateProjectUser - Entered for project id : "+projectCoordinatorList.get(0).getProjectId());
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName,"saveCoord","ProjectServiceImpl --> saveOrUpdateProjectUser - Entered for project id : "+projectCoordinatorList.get(0).getProjectId(),projectCoordinatorList.get(0).getUpdateUser()+"");
		List<ProjectCoordinatorResponse> responseListVo = new ArrayList<ProjectCoordinatorResponse>();
		Integer projectUserCount = projectDao.getProjectUserCount(projectCoordinatorList.get(0).getProjectId());
		projectUserCount += 1;
		if (!CollectionUtils.isEmpty(projectCoordinatorList)) {
			if ("".equals(CommonUtil.nullCheck(projectCoordinatorList.get(0).getEmail()))) {
				ProjectCoordinatorResponse responseVo = new ProjectCoordinatorResponse();
				responseVo.setIsSuccess(0);
				responseVo.setMessage(CommonUtil.invalidParams.getMessage());
				responseVo.setEmail(projectCoordinatorList.get(0).getEmail());
				responseListVo.add(responseVo);
				return responseListVo;
			}
		}
		if (projectCoordinatorList.size() == 2) {
			if ("".equals(CommonUtil.nullCheck(projectCoordinatorList.get(1).getEmail()))) {
				ProjectCoordinatorResponse responseVo = new ProjectCoordinatorResponse();
				responseVo.setIsSuccess(0);
				responseVo.setMessage(CommonUtil.invalidParams.getMessage());
				responseVo.setEmail(projectCoordinatorList.get(0).getEmail());
				responseListVo.add(responseVo);
				return responseListVo;
			}
			if (projectCoordinatorList.get(0).getEmail().equalsIgnoreCase(projectCoordinatorList.get(1).getEmail())) {
				ProjectCoordinatorResponse responseVo = new ProjectCoordinatorResponse();
				responseVo.setIsSuccess(0);
				responseVo.setMessage("Email cannot be duplicate.");
				responseVo.setEmail(projectCoordinatorList.get(0).getEmail());
				responseListVo.add(responseVo);
				return responseListVo;
			}
		}
		for (SecurityUserDto projectUser : projectCoordinatorList) {
			commonDao.saveAPILog(methodName,"saveCoord","Looping coord for email : "+projectUser.getEmail(),projectUser.getUpdateUser()+"");
			ProjectCoordinatorResponse responseVo = new ProjectCoordinatorResponse();
			String userId= null;
			Integer securityUserId = null;
			Integer updateCount = 0;
			Boolean isReactivate = false;
			List<User> user = userDao.getSysSecurityUserDetails(projectUser.getEmail(), projectUser.getProjectId());
			if (user != null && !user.isEmpty()) {
				if (user.size() > 1) {
					responseVo.setIsSuccess(0);
					responseVo.setMessage("Multiple Project Coordinators exist with same Email under this project");
					responseVo.setEmail(projectUser.getEmail());
					responseListVo.add(responseVo);
				}
				securityUserId = user.get(0).getSecurityUserId();
				updateCount = user.get(0).getUpdateCount();
				userId = user.get(0).getUserId();
				if (user.get(0).getIsActive() == 0 && projectUser.getIsActive() == 1) {
					isReactivate = true;
				}
			}
			try {
				if (projectUser.getIsActive() == 1) {
					if (CommonUtil.nullCheck(projectUser.getProjectId()) > 0) {
						Map<String, Object> projectDetails = new HashMap<String, Object>();
						Integer isActive = null;
						projectDetails = projectDao.checkProjectId(projectUser.getProjectId());
						if (projectDetails != null) {
							isActive = (Integer) projectDetails.get("isActive");
						}
						if (CommonUtil.nullCheck(isActive) == 0) {
							throw new Exception("Project not Avaliable");
						}
					}
					String projectCoordinatorValidations = ApplicationConstants.EMPTY_STRING;
					projectCoordinatorValidations = projectService.projectCoordinatorValidations(projectUser);
					if (ApplicationConstants.EMPTY_STRING.equals(projectCoordinatorValidations)) {
						Map<String, String> result = projectDao.getUserIdPrefix(projectUser.getProjectId());
						if ("".equals(CommonUtil.nullCheck(projectUser.getFirstName()))) {
							projectUser.setFirstName(result.get("projectName"));
						}
						if ("".equals(CommonUtil.nullCheck(projectUser.getLastName()))) {
							projectUser.setLastName(result.get("clientName"));
						}
						SecurityUserDto securityUserDto = new SecurityUserDto();
						String prefix = result.get("userIdPrefix");
						if (projectUser.getClientId() == null) {
							projectUser.setClientId(Integer.parseInt(String.valueOf(result.get("clientId"))));
						}
						prefix = prefix.replace(".", ApplicationConstants.EMPTY_STRING);
						prefix = prefix.replace("@", ApplicationConstants.EMPTY_STRING);
						prefix = prefix.replace("-", ApplicationConstants.EMPTY_STRING);
						prefix = prefix.replace("/", ApplicationConstants.EMPTY_STRING);
						prefix = prefix.replace("\\", ApplicationConstants.EMPTY_STRING);
						if (prefix.length() > 8) {
							prefix = prefix.substring(0, 8);
						}
						prefix = prefix + projectUserCount + ApplicationConstants.STR_PERIOD;
						securityUserDto.setSecurityUserId(securityUserId);
						if("".equals(CommonUtil.nullCheck(userId))){
							securityUserDto.setUserId(prefix + projectUser.getProjectId());
						}else{
							securityUserDto.setUserId(userId);
						}
						securityUserDto.setLastName(projectUser.getLastName());
						securityUserDto.setFirstName(projectUser.getFirstName());
						securityUserDto.setEmail(projectUser.getEmail());
						securityUserDto.setOfficeId(1);
						securityUserDto.setClientId(projectUser.getClientId());
						securityUserDto.setProjectId(projectUser.getProjectId());
						securityUserDto.setIsActive(1);
						securityUserDto.setPwrdHash(ApplicationConstants.EMPTY_STRING);
						securityUserDto.setIsClientCoordinator(0);
						securityUserDto.setIsSupervisorFlag(0);
						securityUserDto.setSupervisorUserKey(0);
						securityUserDto.setIsEnforcePasswordExpire(0);
						securityUserDto.setDeleted(0);
						securityUserDto.setUpdateUser(projectUser.getUpdateUser());
						securityUserDto.setIsExternalUser(1);
						securityUserDto.setSource(projectUser.getSource());
						securityUserDto.setUpdateCount(updateCount);
						securityUserDto.setIsDataMigration(projectUser.getIsDataMigration());
						List<UserRolesMappingDto> userRolesMappingList = new ArrayList<UserRolesMappingDto>();
						UserRolesMappingDto userRoles = new UserRolesMappingDto();
						userRoles.setSecurityRoleId(7);
						userRoles.setUpdateCount(0);
						userRoles.setUpdateUser(projectUser.getUpdateUser());
						userRolesMappingList.add(userRoles);
						securityUserDto.setUserRolesMappingDtoList(userRolesMappingList);

						securityUserDto = userService.saveOrUpdateUserRoles(securityUserDto);

						if (securityUserDto.getSecurityUserId() != null && securityUserDto.getSecurityUserId() > 0) {
							responseVo.setIsSuccess(1);
							responseVo.setMessage(securityUserDto.getUpdateCount() > 0 ? isReactivate ? "Project Coordinator Reactivated successfully" :"Project Coordinator Updated successfully" : "Project Coordinator Added successfully");
							responseVo.setEmail(securityUserDto.getEmail());
							if (!isReactivate && !(CommonUtil.nullCheck(securityUserDto.getUpdateCount())>0)) {
								projectUserCount += 1;
							}
						} else if (securityUserDto.getMessage() != null && !securityUserDto.getMessage().isEmpty()) {
							responseVo.setIsSuccess(0);
							responseVo.setMessage(securityUserDto.getMessage());
							responseVo.setEmail(securityUserDto.getEmail());
						}
						responseListVo.add(responseVo);
					} else {
						throw new Exception(projectCoordinatorValidations);
					}
				} else {
					if (user != null && !user.isEmpty()) {
						User usr = user.get(0);
						usr.setIsActive(projectUser.getIsActive());
						usr.setUpdateUser(projectUser.getUpdateUser());
						usr.setUpdateCount(updateCount);
						List<UserRolesMappingDto> roleList = userDao.getUserMappedRoles(usr.getSecurityUserId());
						List<UserRolesMapping> userRoleMappingList = new ArrayList<UserRolesMapping>();
						for (UserRolesMappingDto role : roleList) {
							UserRolesMapping mappingRole = new UserRolesMapping();
							BeanUtils.copyProperties(role, mappingRole);
							userRoleMappingList.add(mappingRole);
						}
						usr.setUserRoleMappingList(userRoleMappingList);
						User user2 = userDao.saveOrUpdateUser(usr);
						if (user2.getIsActive() == 0) {
							responseVo.setIsSuccess(1);
							responseVo.setMessage("Project Coordinator Deactivated successfully");
							responseVo.setEmail(user2.getEmail());
							responseListVo.add(responseVo);
						}
					}else{
						responseVo.setIsSuccess(0);
						responseVo.setMessage("No Active Project Coordinator found");
						responseVo.setEmail(projectUser.getEmail());
						responseListVo.add(responseVo);
					}
				}
			} catch (Exception e) {
				responseVo.setIsSuccess(0);
				responseVo.setMessage(e.getMessage());
				responseVo.setEmail(projectUser.getEmail());
				responseListVo.add(responseVo);
				commonDao.saveAPILog(methodName,"failed saving coord", "Email :" + projectUser.getEmail() + "failed to save because " + ExceptionUtils.getStackTrace(e),projectUser.getUpdateUser()+"");
			}
		}
		return responseListVo;
	}

	@Override
	public String projectCoordinatorValidations(SecurityUserDto projectUser) throws Exception {
         if(projectUser!=null) {
			 if (CommonUtil.nullCheck(projectUser.getEmail()).isEmpty()) {
				 return CommonUtil.invalidParams.getMessage();
			 } else if (projectUser.getEmail()!=null && projectUser.getEmail().length() > 100) {
				 return "Email should not exceed 100 characters";
			 } else if (!EmailValidatorUtil.isValidEmail(projectUser.getEmail())) {
				 return "Email can accept only characters A–Z, a–z, 0–9,!#$%&'*+/=?^_{|}~\". This field should be an email address in the format : user_name@example.co.uk, user-name@example.travel. \"user@name\"@example.com , user%example.com@example.org, customer/department=shipping@example.com";
			 }
			 if (projectUser.getFirstName()!=null && !projectUser.getFirstName().isEmpty() && projectUser.getFirstName().length() > 100) {
				 return "First Name should not exceed 100 characters";

			 }
			 if (projectUser.getLastName() != null && !projectUser.getLastName().isEmpty() && projectUser.getLastName().length() > 200) {
				 return "Last Name should not exceed 200 characters";
			 }
			 if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(projectUser.getPhone()))) {
				 projectUser.setPhone(null);
			 } else if (!Pattern.matches(ApplicationConstants.PhoneNumber_REGEX, projectUser.getPhone().trim())) {
				 return " Phone Number can accept Minimum of 8 Maximum of 15 Digits ";
			 }
		 }
		return ApplicationConstants.EMPTY_STRING;
	}

	@Override
	public ProjectSettingResponseDto getProjectSettingByProjectId(Integer projectId) {
		return projectDao.getProjectSettingByProjectId(projectId);
	}
	
	@Override
	public String deleteProject(Integer projectId, Integer updateUser, String source) throws Exception {
		try{
			Map<String, Object> projectDetails = new HashMap<String, Object>();
			Integer isActive = null;
			projectDetails = projectDao.checkProjectId(projectId);
			if(projectDetails!=null) {
				isActive = (Integer) projectDetails.get("isActive");
			}
			if (CommonUtil.nullCheck(isActive) == 0) {
				return "Invalid Project";
			}
			Integer isFPSProject = projectDao.isFPSProject(projectId);

			if (!"CapsPayOne".equalsIgnoreCase(source) && isFPSProject != null && isFPSProject.compareTo(1) == 0) {
				throw new Exception("This project was created by FPS, it can be deleted via FPS");
			}

			String inUse = ApplicationConstants.EMPTY_STRING;
			inUse = projectDao.checkProjectInUse(projectId);
			if(inUse != null && !EMPTY_STRING.equals(inUse)) {
				return "Cannot delete project - it is in use" ;
			}
			projectDao.deleteProjectByProjectId(projectId, updateUser);

			return "Deleted";
		}catch (Exception e){
			return e.getMessage();
		}

	}

	private void whileListProject(ProjectDto projectDto, Project project) throws Exception {
		if(!projectDto.getIsDataMigration()){
			if (projectDto != null && project != null && projectDto.getClientId() != null && projectDto.getClientId() > 0) {
				Client client = getEntityById(Client.class, projectDto.getClientId());
				if (projectDto.getIsExternalUser() != null && client.getIsEnabledForAutomation() != null && projectDto.getIsExternalUser().equals(1) && client.getIsEnabledForAutomation().compareTo(1) == 0) {
					project.setIsWhiteListedInIPCP(1);
					project.setIpcpAssessmentType(2);
				}
			}
		}
	}

	@Override
	public String saveOrUpdateProject(ProjectDto projectDto, List<SecurityUserDto> projectUser, List<LocationDto> projectLocationList) throws Exception {
		logger.info("Project ServiceImpl -> saveOrUpdateProject");
		return this.saveOrUpdateProject(projectDto, projectUser, projectLocationList, ApplicationConstants.EMPTY_STRING);
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRED, rollbackFor = Exception.class)
	public String saveOrUpdateProject(ProjectDto projectDto, List<SecurityUserDto> projectUser, List<LocationDto> projectLocationList, String requestSource) throws Exception {
		ProjectResponse responseListVo = new ProjectResponse();
		List<ProjectLocationResponse> responseListVo1 = null;
		Integer projectId = null;
		Integer tenantId = null;
		ObjectMapper mapper = new ObjectMapper();

		String result = "";
		Integer isNewProject = 1;
		String contactPhone = "",
				contactName = "",
				contactEmail = "";

		try {
			// Saving project
			Project project = new Project();
			boolean projectNameUpdated = false;
			// check for Concurrency Control
			if (projectDto.getProjectId() != null && projectDto.getProjectId() > 0) {
				project = getEntityById(Project.class, projectDto.getProjectId());
				isNewProject = 0;
			}

			if (projectDto.getProjectId() != null && projectDto.getProjectId() > 0) {
				if (project != null && project.getProjectName() != null && projectDto.getProjectName() != null
						&& !project.getProjectName().equals(projectDto.getProjectName())) {
					projectNameUpdated = true;
				}
				checkConcurrencyControl(project.getUpdateCount(), projectDto.getUpdateCount());
			}

			if (projectDto.getStartOfProducersWeek() == null || projectDto.getStartOfProducersWeek().equals(ApplicationConstants.EMPTY_STRING)) {
				projectDto.setStartOfProducersWeek(null);
			}
			if (projectDto.getPrincipalPhotoStartDate() == null || projectDto.getPrincipalPhotoStartDate().equals(ApplicationConstants.EMPTY_STRING)) {
				projectDto.setPrincipalPhotoStartDate(null);
			}
			if (projectDto.getBudgetTypeId() == null || projectDto.getBudgetTypeId() == 0) {
				projectDto.setBudgetTypeId(null);
			}
			if (projectDto.getClientBillingContactId() == null || projectDto.getClientBillingContactId() == 0) {
				projectDto.setClientBillingContactId(null);
			}
			if (projectDto.getClientProductionJobNumberId() == null || projectDto.getClientProductionJobNumberId() == 0) {
				projectDto.setClientProductionJobNumberId(null);
			}
			if (projectDto.getContractTypeId() == null || projectDto.getContractTypeId() == 0) {
				projectDto.setContractTypeId(null);
			}
			if (projectDto.getCostGroupId() == null || projectDto.getCostGroupId() == 0) {
				projectDto.setCostGroupId(null);
			}
			if (projectDto.getDepartmentId() == null || projectDto.getDepartmentId() == 0) {
				projectDto.setDepartmentId(null);
			}
			if (projectDto.getDiskFormatId() == null || projectDto.getDiskFormatId() == 0) {
				projectDto.setDiskFormatId(null);
			}
			if (projectDto.getHireLocationId() == null || projectDto.getHireLocationId() == 0) {
				projectDto.setHireLocationId(null);
			}
			if (projectDto.getProjectCategoryId() == null || projectDto.getProjectCategoryId() == 0) {
				projectDto.setProjectCategoryId(null);
			}
			if (projectDto.getProjectSpecialRuleId() == null || projectDto.getProjectSpecialRuleId() == 0) {
				projectDto.setProjectSpecialRuleId(null);
			}
			if (projectDto.getReportGroupId() == null || projectDto.getReportGroupId() == 0) {
				projectDto.setReportGroupId(null);
			}
			if (projectDto.getWcGroupId() == null || projectDto.getWcGroupId() == 0) {
				projectDto.setWcGroupId(null);
			}
			if (projectDto.getProductLineId() == null || projectDto.getProductLineId() == 0) {
				projectDto.setProductLineId(null);
			}
			if ("".equals(projectDto.getPayFrequency()) || projectDto.getPayFrequency() == null) {
				projectDto.setPayFrequency(null);
			}
			projectDto.setIsStandardTime((CommonUtil.nullCheck(projectDto.getIsStandardTime())));

			if("".equals(projectDto.getEstimatedWrapDate())) {
				projectDto.setEstimatedWrapDate(null);
			} else if(projectDto.getEstimatedWrapDate() != null) {
				projectDto.setProjectEndDate(projectDto.getEstimatedWrapDate());
			}

			projectDto.setProjectName(CommonUtil.nullCheck(projectDto.getProjectName()).trim());
			// Checks for dulpicate projects
			boolean duplicateProjectName = false;
			String checkProject = ApplicationConstants.EMPTY_STRING;
			checkProject = projectDao.checkForDuplicateProjectName(projectDto.getClientId(), projectDto.getProjectName(), projectDto.getProjectId());
			if ((checkProject != null) && (checkProject.length() > 0)) {
				duplicateProjectName = true;
			}

			// Checks for duplicate Job Number
			boolean duplicateJobNumber = false;
			String checkJobNumber = ApplicationConstants.EMPTY_STRING;
			boolean isFPSProject = BooleanUtils.toBoolean(projectDao.isFPSProject(projectDto.getProjectId()));
			if (!projectDto.isDuplicateJobNumber() || isFPSProject) {
				if (projectDto.getJobNumber().trim().length() > 0) {
					checkJobNumber = projectDao.checkForDuplicateJobNumber(projectDto.getClientId(), projectDto.getJobNumber(), projectDto.getProjectId());
					if ((checkJobNumber != null) && (checkJobNumber.length() > 0)) {
						duplicateJobNumber = true;
					}
				}
			}

			if (projectDto.getAmJobNumber() == null) {
				projectDto.setAmJobNumber(0);
			}

			// Save/Update
			if(projectDto.getIsExternalUser() == 1 && CommonUtil.nullCheck(projectDto.getExtrasProjectTypeId()) == 0){
				projectDto.setExtrasProjectTypeId(project.getExtrasProjectTypeId());
			}
			if (projectDto.getProjectId() == null || projectDto.getProjectId() <= 0) {
				if (projectDto.getIsTaxIncentiveProject() == null && projectDto.getIsExternalUser() != 1) {
					throw new Exception("Cannot create project - Tax Incentive Project must be choosen");
				}
				if (duplicateProjectName) {
					throw new Exception("Cannot create project - project name has been used on another row.");
				} else if (duplicateJobNumber) {
					throw new Exception("Job number cannot be duplicated.");
				} else {
					BeanUtils.copyProperties(projectDto, project);
					project.setProjectId(null);
					project.setUpdateCount(0);
					project.setUpdateDatetime(new Date());
					whileListProject(projectDto, project);
					project = this.projectDao.saveOrUpdateProject(project);

					BeanUtils.copyProperties(project, projectDto);
				}

			} else {
				// update/delete row
				if (duplicateProjectName) {
					throw new Exception("Cannot save project - project name has been used on another row.  Change it and try again.");

				} else if (duplicateJobNumber && projectDto.getDeleted() != 1) {
					throw new Exception("Job number cannot be duplicated.");

				} else {
					if (CapsPayOneSource.equalsIgnoreCase(requestSource)) {
						BeanUtils.copyProperties(projectDto, project, "contactEmail", "contactName", "contactPhone", "costGroupId");
					} else {
						BeanUtils.copyProperties(projectDto, project, "contactEmail", "contactName", "contactPhone");
					}

					project.setUpdateCount(projectDto.getUpdateCount() + 1);
					project.setUpdateDatetime(new Date());
					whileListProject(projectDto, project);
					project = this.projectDao.saveOrUpdateProject(project);

					BeanUtils.copyProperties(project, projectDto);
				}
			}
			projectId = project.getProjectId();
			tenantId = project.getTenantId();

			String msg = projectDto.getUpdateCount() > 0 ? "Project Updated Successfully" : "Project Created Successfully";
			responseListVo.setIsSuccess(1);
			responseListVo.setMessage(msg);
			responseListVo.setProjectId(projectDto.getProjectId());

			// Saving Project location
            if (projectLocationList != null && !projectLocationList.isEmpty()) {
				ProjectLocationDataDto projectLocationDtoList = new ProjectLocationDataDto();
				projectLocationDtoList.setProjectId(projectDto.getProjectId());
				projectLocationDtoList.setUpdateUser(projectDto.getUpdateUser());
				projectLocationDtoList.setSource(projectDto.getSource());
				projectLocationDtoList.setIsExternalUser(projectDto.getIsExternalUser());
				projectLocationDtoList.setLocationList(projectLocationList);

				responseListVo1 = projectLocationService.saveOrUpdateProjectLocations(projectLocationDtoList);
				List<ProjectLocationResponse> erroredResponseList = responseListVo1.stream().filter(e -> CommonUtil.nullCheck(e.getIsSuccess()) == 0).collect(Collectors.toList());
				if (!erroredResponseList.isEmpty()) {
					responseListVo.setProjectLocationResponseList(erroredResponseList);
					throw new Exception("An error occurred. Please see details.");
				}
				responseListVo.setProjectLocationResponseList(responseListVo1);
			}

			// Saving Project User
			if(!projectDto.getIsDataMigration()){
				List<ProjectCoordinatorResponse> coordinatorResponseListVo1 = new ArrayList<ProjectCoordinatorResponse>();
				if (!projectUser.isEmpty() && CommonUtil.nullCheck(projectDto.getIsExternalUser()) == 1) {
					if (!projectUser.isEmpty()) {

						contactEmail = projectUser.get(0).getEmail();
						contactName = CommonUtil.nullCheck(projectUser.get(0).getFirstName()) + " " + CommonUtil.nullCheck(projectUser.get(0).getLastName());
						contactPhone = CommonUtil.nullCheck(projectUser.get(0).getPhone());

						for (SecurityUserDto user : projectUser) {
							user.setProjectId(projectDto.getProjectId());
							user.setClientId(projectDto.getClientId());
							user.setUpdateUser(projectDto.getUpdateUser());
							user.setIsDataMigration(projectDto.getIsDataMigration());
						}
						coordinatorResponseListVo1 = projectService.saveOrUpdateProjectUser(projectUser);
						List<ProjectCoordinatorResponse> erroredResponseList = coordinatorResponseListVo1.stream().filter(e -> CommonUtil.nullCheck(e.getIsSuccess()) == 0).collect(Collectors.toList());
						if (!erroredResponseList.isEmpty()) {
							responseListVo.setProjectCoordinatorResponseList(erroredResponseList);
							throw new Exception("An error occurred. Please see details.");
						}
						responseListVo.setProjectCoordinatorResponseList(coordinatorResponseListVo1);
					}
				}
				// Updating Contact Info for UI
				if (isNewProject == 1 && coordinatorResponseListVo1 != null && !coordinatorResponseListVo1.isEmpty()
						&& !ApplicationConstants.EMPTY_STRING.equals(coordinatorResponseListVo1.get(0).getMessage())) {
					projectDao.updateContactInfo(contactName.trim(), contactEmail, contactPhone.trim(), projectDto.getProjectId());
				}
			}
			if (projectNameUpdated) {
				projectDao.updateStudioPlusOrgStatus(projectDto.getProjectId(), 0);
			}

		} catch (Exception e) {
			responseListVo.setIsSuccess(0);
			responseListVo.setMessage(e.getMessage());
			responseListVo.setProjectId(null);

			if(responseListVo.getProjectCoordinatorResponseList() != null && responseListVo.getProjectCoordinatorResponseList().size() >0){
				List<ProjectCoordinatorResponse> erroredCoordinator = responseListVo.getProjectCoordinatorResponseList().stream().filter(error -> error.getIsSuccess() != 1).collect(Collectors.toList());
				responseListVo.setProjectCoordinatorResponseList(erroredCoordinator == null || erroredCoordinator.isEmpty() ? null : erroredCoordinator);
			}

			if(responseListVo.getProjectLocationResponseList() != null && responseListVo.getProjectLocationResponseList().size() >0){
				List<ProjectLocationResponse> erroredLocation = responseListVo.getProjectLocationResponseList().stream().filter(error -> error.getIsSuccess() != 1).collect(Collectors.toList());
				responseListVo.setProjectLocationResponseList(erroredLocation == null || erroredLocation.isEmpty() ? null : erroredLocation);
			}

			result = mapper.writeValueAsString(responseListVo);
			throw new Exception(result);
		}
		if (!CapsPayOneSource.equalsIgnoreCase(projectDto.getSource())) {
			if (projectId != null && projectId > 0) {
				String action = isNewProject == 0 ? "Update" : "Add";
				ProjectEventDto projectEventDto = new ProjectEventDto(projectId);
				projectEventProducerFPSProxy.sendEvent(projectEventDto, ActionType.resolve(action));

			}
		}

		if (responseListVo1 != null && !responseListVo1.isEmpty()) {
            for (ProjectLocationResponse response : responseListVo1) {
				String action = "Add";
				if (response.getMessage().contains("Updated")) {
					action = "Update";
				} else if (response.getMessage().contains("Deleted")) {
					action = "Delete";
				}
				Integer projectLocationId = response.getProjectLocationId();
				if (!CapsPayOneSource.equalsIgnoreCase(projectDto.getSource())) {
					if (projectLocationId != null && projectLocationId > 0) {
						ProjectLocationEventDto projectLocationEventDto = new ProjectLocationEventDto(projectLocationId);
						projectLocationEventProducerFPSProxy.sendEvent(projectLocationEventDto, ActionType.resolve(action));
					}
				}
			}
		}

		result = mapper.writeValueAsString(responseListVo);
		return result;
	}
	@Override
	public ProjectDto setProjectDefaultValues(ProjectDto projectDto) throws Exception {
		try {
			Integer securableId = ApplicationConstants.ClProject_AllowDuplicateJobNumbers;
			ClientHeaderComboDto defaultValues = new ClientHeaderComboDto();
			Boolean isCommercialsClient;
			Project existingProjectDto = new Project();
			List<ClientHeaderComboDto> clientDetails = null;
			if ("CapsPayOne".equalsIgnoreCase(projectDto.getSource()) || "".equals(CommonUtil.nullCheck(projectDto.getIsExternalUser() + ""))) {
				projectDto.setIsExternalUser(1);
				projectDto.setIsStandardTime(1);
				MporOtApprovalStatusDto mporOtApprovalStatusDto = isLineProducerAndMpApproved(projectDto.getClientId(), projectDto.getProjectId());
				projectDto.setIs111MpApproved(mporOtApprovalStatusDto.getClIs111MpApproved());
				projectDto.setIs111LineProducerOtApproved(mporOtApprovalStatusDto.getClIs111LineProducerOtApproved());
			}
			clientDetails = clientService.getCurrentClientDetailByClientIdAndISExternalForALL(projectDto.getClientId(), projectDto.getUpdateUser());
			if (CollectionUtils.isEmpty(clientDetails)) {
				throw new Exception("Invalid Client User");
			} else {
				defaultValues = clientDetails.get(0);
			}
			if (CommonUtil.nullCheck(projectDto.getProjectId()) == 0) {

					isCommercialsClient = defaultValues.getClientTypeId() == 1 ? true : false;
					if (!isCommercialsClient) {
						projectDto.setIsWaiveMP(defaultValues.getWaiveMp());
					} else {
						projectDto.setIsAllowWalkingMeals(1);
						projectDto.setIsWaiveMP(0);
					}
					if (projectDto.getJobNumber() == null) {
						projectDto.setJobNumber("");
					}
					projectDto.setClientName(defaultValues.getClientName());
					projectDto.setUserIdPrefix(defaultValues.getUserIdPrefix());
					if (CommonUtil.nullCheck(projectDto.getIsExternalUser()) == 1) {
						projectDto.setIsSickTimeAccrual(defaultValues.getIsSickTimeAccrual());
						projectDto.setIsNoBillingCutOffs(defaultValues.getIsNoBillingCutoffs());
						projectDto.setIsUseCostCodeMapping(defaultValues.getUseCostcodeMapping());

					} else {
						Integer costcode = CommonUtil.nullCheck(defaultValues.getUseCostcodeMapping()) == 0 ? 1 : defaultValues.getUseCostcodeMapping();
						projectDto.setIsUseCostCodeMapping(costcode);
						Integer noBillingCutOff = CommonUtil.nullCheck(defaultValues.getIsNoBillingCutoffs()) == 0 ? 1 : defaultValues.getIsNoBillingCutoffs();
						projectDto.setIsNoBillingCutOffs(noBillingCutOff);
					}
					if (projectDto.getTrackingKeySetId() == null) {
						projectDto.setTrackingKeySetId(defaultValues.getTrackingKeySetId());
					}
					if (projectDto.getProjectSpecialRuleId() == null) {
						projectDto.setProjectSpecialRuleId(defaultValues.getProjectSpecialRuleId());
					}
					if (projectDto.getDepartmentId() == null) {
						projectDto.setDepartmentId(defaultValues.getDepartmentId());
					}
					if (projectDto.getProjectCategoryId() == null) {
						projectDto.setProjectCategoryId(defaultValues.getProjectCategoryId());
					}

					if (projectDto.getReportGroupId() == null) {
						projectDto.setReportGroupId(defaultValues.getReportGroupId());
					}
					if (projectDto.getDiskFormatId() == null) {
						projectDto.setDiskFormatId(defaultValues.getDiskFormatId());
					}
					if (projectDto.getStartOfProducersWeek() == null) {
						projectDto.setStartOfProducersWeek(defaultValues.getStartOfProducersWeek());
					}

					if (projectDto.getGarnishmentWorkWeek() == null) {
						projectDto.setGarnishmentWorkWeek(0);
					}
					if (projectDto.getIsExcludeFromWCompValidation() == null) {
						projectDto.setIsExcludeFromWCompValidation(0);
					}
					if (projectDto.getIsAllowSpecialCharacterTKValues() == null) {
						projectDto.setIsAllowSpecialCharacterTKValues(0);
					}
					if (defaultValues.getIsOnboardedToStudioPlus() == 1 || defaultValues.getIsEnabledForAutomation() == 1) {
						projectDto.setIsOnboardedToStudioPlus(1);
					} else {
						projectDto.setIsOnboardedToStudioPlus(0);
					}
					if (projectDto.getIsExternalUser() != null
							&& projectDto.getIsExternalUser() == 1
							&& defaultValues.getIsEnabledForAutomation() != null
							&& defaultValues.getIsEnabledForAutomation() == 1
							&& !projectDto.getIsDataMigration()) {
						projectDto.setIsWhiteListedInIPCP(1);
						projectDto.setIpcpAssessmentType(2);
					}
					if (projectDto.getIsWaiveMP() == 1) {
						projectDto.setIsOptionToWaiveMP(1);
					}
					if (projectDao.getAllowDuplicateJobPermission(projectDto.getUpdateUser(), securableId) == 1) {
						projectDto.setDuplicateJobNumber(true);
					} else {
						projectDto.setDuplicateJobNumber(false);
					}
					if (CommonUtil.nullCheck(projectDto.getEorId()) != 1 && CommonUtil.nullCheck(projectDto.getEorId()) != 3) {
						projectDto.setEorId(1);
					}
					if (CommonUtil.nullCheck(defaultValues.getIgnorePremiumOt()) == 1) {
						projectDto.setIsIgnorePremiumOT(1);
					}
					projectDto.setIsAllowClientUse(CommonUtil.nullCheck(projectDto.getIsAllowClientUse()));
					projectDto.setIsDefaultOnProd(CommonUtil.nullCheck(projectDto.getIsDefaultOnProd()));
					projectDto.setIsDefaultSUIOnResident(CommonUtil.nullCheck(projectDto.getIsDefaultSUIOnResident()));
					projectDto.setIsDefaultWCOnResident(CommonUtil.nullCheck(projectDto.getIsDefaultWCOnResident()));
				if (CommonUtil.nullCheck(defaultValues.getIsPaySheetPerTimecard()) == 1) {
					projectDto.setIsPaySheetPerTimecard(1);
				} else {
					projectDto.setIsPaySheetPerTimecard(0);
				}
			} else {
				existingProjectDto = clientDao.getEntityById(Project.class, projectDto.getProjectId());
				//set default values for existing projet
				projectDto.setIsAllowWalkingMeals(existingProjectDto.getIsAllowWalkingMeals());
				projectDto.setIsWaiveMP(existingProjectDto.getIsWaiveMP());
				projectDto.setJobNumber(projectDto.getJobNumber());
				projectDto.setIsSickTimeAccrual(existingProjectDto.getIsSickTimeAccrual());
				projectDto.setIsIgnorePremiumOT(existingProjectDto.getIsIgnorePremiumOT());
				projectDto.setIsNoBillingCutOffs(existingProjectDto.getIsNoBillingCutOffs());
				projectDto.setIsUseCostCodeMapping(existingProjectDto.getIsUseCostCodeMapping());
				projectDto.setTrackingKeySetId(existingProjectDto.getTrackingKeySetId());
				projectDto.setProjectSpecialRuleId(existingProjectDto.getProjectSpecialRuleId());
				projectDto.setDepartmentId(existingProjectDto.getDepartmentId());
				projectDto.setProjectCategoryId(existingProjectDto.getProjectCategoryId());
				projectDto.setReportGroupId(existingProjectDto.getReportGroupId());
				projectDto.setDiskFormatId(existingProjectDto.getDiskFormatId());
				projectDto.setStartOfProducersWeek(existingProjectDto.getStartOfProducersWeek());
				projectDto.setGarnishmentWorkWeek(existingProjectDto.getGarnishmentWorkWeek());
				projectDto.setIsExcludeFromWCompValidation(existingProjectDto.getIsExcludeFromWCompValidation());
				projectDto.setIsAllowSpecialCharacterTKValues(existingProjectDto.getIsAllowSpecialCharacterTKValues());
				projectDto.setIsOptionToWaiveMP(existingProjectDto.getIsOptionToWaiveMP());
				projectDto.setIsDefaultOnProd(CommonUtil.nullCheck(existingProjectDto.getIsDefaultOnProd()));
				projectDto.setClientId(existingProjectDto.getClientId());
				projectDto.setIsForceZeroScale(existingProjectDto.getIsForceZeroScale());
				projectDto.setIsAllowPayBelowScale(existingProjectDto.getIsAllowPayBelowScale());
				projectDto.setUpdateCount(existingProjectDto.getUpdateCount());
				projectDto.setProjectOrgId(existingProjectDto.getProjectOrgId());
				if(!projectDto.getProjectName().equalsIgnoreCase(existingProjectDto.getProjectName())){
					projectDto.setIsUpdateFMSOrg(true);
				}
				projectDto.setIsPaySheetPerTimecard(CommonUtil.nullCheck(existingProjectDto.getIsPaySheetPerTimecard()));
				projectDto.setIsStandardTime(existingProjectDto.getIsStandardTime());
				if (defaultValues.getIsOnboardedToStudioPlus() == 1 || defaultValues.getIsEnabledForAutomation() == 1) {
					projectDto.setIsOnboardedToStudioPlus(1);
				} else {
					projectDto.setIsOnboardedToStudioPlus(0);
				}
				if (projectDto.getIsExternalUser() != null
						&& projectDto.getIsExternalUser() == 1
						&& defaultValues.getIsEnabledForAutomation() != null
						&& defaultValues.getIsEnabledForAutomation() == 1) {
					projectDto.setIsWhiteListedInIPCP(1);
					projectDto.setIpcpAssessmentType(2);
				}
			}
			if (CommonUtil.nullCheck(projectDto.getIsExternalUser()) == 1 &&
					(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(projectDto.getIsActive() + "")) || "null".equals(CommonUtil.nullCheck(projectDto.getIsActive() + "")))) {
				projectDto.setDeleted(0);
				projectDto.setIsActive(1);
			}
		} catch (Exception e) {
			throw e;
		}
		return projectDto;
	}

	@Override
	public List<Map<String,Object>> getProjectDetailsList() throws Exception {
		return projectDao.getProjectDetailsList();
	}

	public List<Map<String, Object>> getAllProjects(Integer clientId,String prodCo,String prodNumber) throws Exception{
		logger.info("ProjectServiceImpl --> getAllProjects - Entered for client id : "+clientId);
		return projectDao.getAllProjects(clientId,prodCo,prodNumber);
	}

	public List<Map<String, Object>> getProjectDetailsByParams(Integer clientId, String searchString) throws Exception{
		List<Map<String, Object>> projectDetails = new ArrayList<Map<String, Object>>();
		projectDetails = projectDao.getProjectDetailsByParams(clientId, searchString);
		return projectDetails;
	}

	public List<Map<String, Object>> getCostCodesByEOR(Integer eorId,String costCode,String description) throws Exception {
		logger.info("ProjectServiceImpl --> getCostCodesByEOR - Entered for eor id : "+eorId);
		return projectDao.getCostCodesByEOR(eorId,costCode,description);
	}

	public List<Map<String, Object>> getCostCodes(Integer projectId,String costCode,String description) throws Exception {
		logger.info("ProjectServiceImpl --> getCostCodes - Entered for project id : "+projectId);
		return projectDao.getCostCodes(projectId,costCode,description);
	}

	@Override
	public void updateTaxFrequenciesForTimecardsAndBatches(Long projectId, String taxFrequency) throws Exception {
		logger.info("ProjectServiceImpl --> updateTaxFrequenciesForTimecardsAndBatches - Entered for project id : " + projectId);
		if (projectId != null && projectId > 0 && taxFrequency != null && !taxFrequency.isEmpty()) {
			List<Long> batchIds = projectDao.getBatchesByProjectId(projectId);
			if (batchIds != null && !batchIds.isEmpty()) {
				for (Long batchId : batchIds) {
					Long isFinalized = projectDao.getBatchIsFinalized(batchId);
					if (isNullOrNegative(isFinalized)) {
						Batch batch = getEntityById(Batch.class, batchId);
						batch.setTaxFrequency(taxFrequency);
						batchService.updateTaxFrequenciesForTimecards(batchId, taxFrequency);
					}
				}
			}
		}
	}

	public List<EorRecordDto> getEorRecordList(EorSearchRequestDto eorSearchRequestDto) throws Exception {
		if (logger.isInfoEnabled()) {
			logger.info("Entered getEorRecordList with request: {}", eorSearchRequestDto);
		}

		List<EorRecordDto> result = projectDao.getEorRecordList(eorSearchRequestDto);

		if (logger.isDebugEnabled()) {
			logger.debug("Fetched {} EOR records for clientId={}",
					(result != null ? result.size() : 0),
					eorSearchRequestDto.getClientId());
		}

		return result;
	}

	@Override
	public Integer getIsStandardTimeData(Integer clientId) {
		return projectDao.getIsStandardTimeData(clientId);
	}

	@Override
	public MporOtApprovalStatusDto isLineProducerAndMpApproved(Integer clientId, Integer projectId) {
		MporOtApprovalStatusDto mporOtApprovalStatusDto = projectDao.isLineProducerAndMpApproved(clientId, projectId);
		return mporOtApprovalStatusDto;
	}

	@Override
	public Map<String, Object> getClientAndProjectFMSOrgDetails(Integer projectId){
		Map<String, Object> fmsPOrgDetails = null;
		fmsPOrgDetails = projectDao.getClientAndProjectFMSOrgDetails(projectId);
		return fmsPOrgDetails;
	}
}