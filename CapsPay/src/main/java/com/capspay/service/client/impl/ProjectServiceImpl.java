package com.capspay.service.client.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import org.apache.commons.lang.StringUtils;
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

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.security.UserDao;
import com.capspay.dto.client.IpcpProjectDto;
import com.capspay.dto.client.IpcpResponseDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.common.ProjectCoordinatorResponse;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.UserRolesMappingDto;
import com.capspay.model.client.Project;
import com.capspay.model.security.User;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.client.ClientCoordinatorService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.security.UserService;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.StudioPlusPermisionEnum;
import com.capspay.upload.studioplus.StudioPlusUserService;
import com.capspay.upload.studioplus.vo.AddMemberToOrgResponse;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.upload.studioplus.vo.RemoveMemberToOrgResponse;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.combo.LocationComboDto;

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
	CommonDao commonDao;
	
	@Autowired
	private ProjectService projectService;
	
	@Autowired
	UserDao userDao;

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
				sortParams.append("projectName " + sortOrder);
			} else {
				if ("description".equalsIgnoreCase(sortColumn)) {
					sortParams.append("description " + sortOrder);
				} else if ("contractType".equalsIgnoreCase(sortColumn)) {
					sortParams.append("contractType " + sortOrder);
				} else if ("isActive".equalsIgnoreCase(sortColumn)) {
					sortParams.append("isActive " + sortOrder);
				} else if ("numberOfBatches".equalsIgnoreCase(sortColumn)) {
					sortParams.append("numberOfBatches " + sortOrder);
				} else if ("contactName".equalsIgnoreCase(sortColumn)) {
					sortParams.append("contactName " + sortOrder);
				} else if ("jobNumber".equalsIgnoreCase(sortColumn)) {
					sortParams.append("jobNumber " + sortOrder);
				} else {
					sortParams.append("projectName " + sortOrder);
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
		try {
			Project project = new Project();
			boolean projectNameUpdated  = false;
			// check for Concurrency Control
			if (projectDto.getProjectId() != null && projectDto.getProjectId() > 0) {
				project = getEntityById(Project.class, projectDto.getProjectId());
				if(project != null && project.getProjectName() != null && projectDto.getProjectName() != null 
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
			if (projectDto.getPayFrequency()=="" || projectDto.getPayFrequency()==null ) {
							projectDto.setPayFrequency(null);
			}				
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
			if(!projectDto.isDuplicateJobNumber()) {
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
					
					project = this.projectDao.saveOrUpdateProject(project);
					if (projectDto.getIsExternalUser().equals(1)) {
						if ((project.getProjectId() != null) && project.getProjectId() > 0 && project.getContactEmail() != null && !project.getContactEmail().isEmpty()) {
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
					BeanUtils.copyProperties(project, projectDto);
				}

			} 
			else if(projectDto.getIsExternalUser().equals(1) && projectDto.getProjectId() != null){		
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
					project.setUpdateDatetime(new Date());					
					project = this.projectDao.saveOrUpdateProject(project);	
					UserDto existingUser = projectDao.getActiveUserByProjectId(projectDto.getProjectId());					
					if ((project.getProjectId() != null) && project.getProjectId() > 0 && (existingUser != null && !existingUser.getEmail().equalsIgnoreCase(projectDto.getContactEmail()))
								&& (project.getContactEmail() != null && !project.getContactEmail().isEmpty())) {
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
							if(!"".equals(CommonUtil.nullCheck(securityUserDto.getUserId()))) 
							{
								projectDao.setStatusForExistingProjectCoordinator(existingUser.getSecurityUserId());
							}
					}					
					BeanUtils.copyProperties(project, projectDto);
				}			
			
			}else {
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
				
				// Project Location 1
				if (projectDto.getLocationId1() != null && projectDto.getIsLatestProjectLocation1() == 1) {
					if (projectDto.getProjectLocationId1() == null || projectDto.getProjectLocationId1() <= 0) {
						projectLocationDto.setProjectLocationId(null);
						projectLocationDto.setUpdateCount(0);
					} else {
						projectLocationDto.setProjectLocationId(projectDto.getProjectLocationId1());
						projectLocationDto.setUpdateCount(projectDto.getProjectLocationUpdateCount1());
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
					if (!projectLocationDto.getCountry().equalsIgnoreCase("US")) {
						throw new Exception("Project Location 1 ERROR");
					} else {
						projectLocationDto = projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
						
						if (StringUtils.isBlank(projectLocationDto.getGeocode())) {
							projectDto.setMessage("Project Location 1 ERROR");
							return projectDto;
						} else {
							projectDto.setProjectLocationId1(projectLocationDto.getProjectLocationId());
							projectDto.setProjectLocationUpdateCount1(projectLocationDto.getUpdateCount());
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
					if (!projectLocationDto.getCountry().equalsIgnoreCase("US")) {
						throw new Exception("Project Location 2 ERROR");
					} else {
						projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
	
						if (StringUtils.isBlank(projectLocationDto.getGeocode())) {
							projectDto.setMessage("Project Location 2 ERROR");
							return projectDto;
						} else {
							projectDto.setProjectLocationId2(projectLocationDto.getProjectLocationId());
							projectDto.setProjectLocationUpdateCount2(projectLocationDto.getUpdateCount());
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
					if (!projectLocationDto.getCountry().equalsIgnoreCase("US")) {
						throw new Exception("Project Location 3 ERROR");
					} else {
						projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
	
						if (StringUtils.isBlank(projectLocationDto.getGeocode())) {
							projectDto.setMessage("Project Location 3 ERROR");
							return projectDto;
						} else {
							projectDto.setProjectLocationId3(projectLocationDto.getProjectLocationId());
							projectDto.setProjectLocationUpdateCount3(projectLocationDto.getUpdateCount());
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
					if (!projectLocationDto.getCountry().equalsIgnoreCase("US")) {
						throw new Exception("Project Location 4 ERROR");
					} else {
						projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
	
						if (StringUtils.isBlank(projectLocationDto.getGeocode())) {
							projectDto.setMessage("Project Location 4 ERROR");
							return projectDto;
						} else {
							projectDto.setProjectLocationId4(projectLocationDto.getProjectLocationId());
							projectDto.setProjectLocationUpdateCount4(projectLocationDto.getUpdateCount());
						}
					}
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
					filterParams.append(" AND projectName LIKE '%" + filter.getValue() + "%'");	
				} else if ("description".equals(filter.getProperty())) {
					filterParams.append(" AND description LIKE '%" + filter.getValue() + "%'");	
				} else if ("contractType".equals(filter.getProperty())) {
					filterParams.append(" AND contractType LIKE '%" + filter.getValue() + "%'");	
				} else if ("jobNumber".equals(filter.getProperty())) {
					filterParams.append(" AND jobNumber LIKE '%" + filter.getValue() + "%'");	
				}
			}
		} else {
			filterParams.append(EMPTY_STRING);	
		}
		return filterParams;
	}
	
	
	@Override
	public ProjectDto createFolderOnStusioPlus(ProjectDto projectDto, ProjectInfoVO projectInfo, int isNewProject) throws Exception {
		logger.info("ProjectServiceImpl -> createFolderOnStusioPlus");
		FileDataVO fileDataVO = new FileDataVO();
		fileDataVO.setClientId(projectDto.getClientId());
		fileDataVO.setProjectId(projectDto.getProjectId());
		fileDataVO.setProjectName(projectDto.getProjectName());
		String errorMsg = "";
		
		if((projectInfo.getIsStudioPlusClientFolderCreated()!=null || projectInfo.getIsEnabledForAutomation() != null) && 
				(projectInfo.getIsStudioPlusClientFolderCreated()>0 || projectInfo.getIsEnabledForAutomation() > 0)) {
			if((isNewProject==1 && projectDto.getIsOnboardedToStudioPlus()==1)  || 
					(projectDto.getIsOnboardedToStudioPlus()==1 && projectInfo.getIsStudioPlusFolderCreated()==0)) {
				
				logger.info(projectDto.getProjectId()+" - Onboarding to Studio+");
				CreateOrgResponse createOrgResponse = studioPlusOrganizationService.createOrgProcess(fileDataVO);
				if(createOrgResponse.getErrors() == null) {
					projectDao.updateStudioPlusOrgStatus(projectDto.getProjectId(), 1);
					logger.info(projectDto.getProjectId()+" - Onboarding to Studio+ Successfully");	
				}else {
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
		logger.info("ProjectServiceImpl -> addUserProvisionToFolders ");
		FileDataVO fileDataVO = new FileDataVO();
		fileDataVO.setClientId(projectDto.getClientId());
		fileDataVO.setProjectId(projectDto.getProjectId());
		fileDataVO.setProjectName(projectDto.getProjectName());
		List<StudioPlusClientCoordinatorDto> coordinatorList = clientService.getclientCoordinatorList(fileDataVO.getClientId());
		List<StudioPlusClientCoordinatorDto> existUserPermisionList = projectDao.getStudioPlusProjectUserPermisionList(projectDto.getClientId(), projectDto.getProjectId());
		List<StudioPlusClientCoordinatorDto> userPermisionList = new ArrayList<StudioPlusClientCoordinatorDto>();
		
		userPermisionList = coordinatorList.stream().filter(e -> !existUserPermisionList.contains(e))
				.collect(Collectors.toList());
		if(userPermisionList.isEmpty() && existUserPermisionList.isEmpty()) {
			logger.info("userPermisionList and existUserPermisionList is empty");
			userPermisionList = coordinatorList;
		}
		StringBuilder message = new StringBuilder();
		
		if(projectDto.getIsOnboardedToStudioPlus()!=null && projectDto.getIsOnboardedToStudioPlus() == 1 && projectDto.getDeleted() == 0) {
			AddMemberToOrgResponse addMemberToOrgResponse =  null;
			
			
			for(StudioPlusClientCoordinatorDto coordinator : userPermisionList) {
				logger.info("Add User Provision to the folder in Studio+");
				addMemberToOrgResponse = studioPlusUserService.addUserToOrgProcess(fileDataVO,coordinator);
				if(addMemberToOrgResponse == null || addMemberToOrgResponse.getErrors() != null){
					message.setLength(0);
					message.append(addMemberToOrgResponse == null ? "Error contacting Studio+. 400 Error."
							: "Error while adding coordinators to folders of the client "+projectDto.getClientName()+" for below reason\n");
					for(int i=0; i<addMemberToOrgResponse.getErrors().length; i++) {
						message.append("-  "+addMemberToOrgResponse.getErrors()[i].getMessage()+"\n");
						logger.error(addMemberToOrgResponse.getErrors()[i].getMessage());
					}
					throw new Exception("Error while adding coordinators to the folders for client "+projectDto.getClientName());
				}else {
					clientService.insertStudioPlusUserPermision(fileDataVO,coordinator,projectDto.getUpdateUser(),StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
				}
				coordinator.setIsAdd(1);
				coordinatorService.sendEmailToCoordinators(coordinator, projectDto.getClientName());
			}
			if(projectDto.getIsExternalUser() == 1) {
				addProjectCoordinator(projectDto, fileDataVO);	
				
			}
			
		}else if (projectDto.getIsOnboardedToStudioPlus()!=null && 
					(projectDto.getIsOnboardedToStudioPlus() == 0 || 
						(projectDto.getIsOnboardedToStudioPlus()==1 && projectDto.getDeleted() == 1))) {
			
			RemoveMemberToOrgResponse removeMemberToOrgResponse =  null;
			
			for(StudioPlusClientCoordinatorDto coordinator : userPermisionList) {
				logger.info("Add User Provision to the folder in Studio+");
				removeMemberToOrgResponse = studioPlusUserService.removeUserToOrgProcess(fileDataVO,coordinator);
				if(removeMemberToOrgResponse == null || removeMemberToOrgResponse.getErrors()!=null) {
					message.setLength(0);
					message.append(removeMemberToOrgResponse == null ? "Error contacting Studio+. 400 Error."
							: "Error while removing coordinators from folders of the client "+projectDto.getClientName()+" for below reason \n");
					for(int i=0; i<removeMemberToOrgResponse.getErrors().length; i++) {
						message.append("-  "+removeMemberToOrgResponse.getErrors()[i].getMessage()+"\n");
						logger.error(removeMemberToOrgResponse.getErrors()[i].getMessage());
					}
					throw new Exception("Error while removing coordinators from the folders for client "+projectDto.getClientName());
				}else {
					clientService.updateStudioPlusUserPermision(fileDataVO,coordinator,projectDto.getUpdateUser(),StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
				}
				coordinator.setIsRemove(1);
				coordinatorService.sendEmailToCoordinators(coordinator, projectDto.getClientName());
			}
			if(projectDto.getIsExternalUser() == 1) {
				UserDto projectUser = projectDao.getActiveUserByProjectId(projectDto.getProjectId());				
				removeProjectCoordinator(projectDto,fileDataVO);				
				userService.deleteProjectCoordinator(projectDto.getProjectId(),projectUser.getSecurityUserId());				
			}
		}
		
		return projectDto;
	
	}
	
	
	@Override
	public ProjectDto onboardProjectToStudioPlus(ProjectDto projectDto, int isNewProject) throws Exception{
		logger.info("ProjectServiceImpl -> onboardProjectToStudioPlus");
		
		if(environment.getProperty("STUDIO_CLIENT")!= null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
			ProjectInfoVO projectInfo = projectDao.getProjectNameByIdFromXml(projectDto.getProjectId());
			if(projectInfo != null){
				int isProjectOnboardedBefore = projectInfo.getIsStudioPlusFolderCreated();
				if((CommonUtil.nullCheck(projectInfo.getIsStudioPlusClientFolderCreated()) != 0 || CommonUtil.nullCheck(projectInfo.getIsEnabledForAutomation()) != 0) && 
						(CommonUtil.nullCheck(projectInfo.getIsStudioPlusClientFolderCreated()) == 1) || CommonUtil.nullCheck(projectInfo.getIsEnabledForAutomation()) == 1) {
					try {
						if(projectDto.getDeleted() == 0) {
							projectDto = createFolderOnStusioPlus(projectDto, projectInfo, isNewProject);
						}
						if((projectDto.getIsOnboardedToStudioPlus() == 1 && isProjectOnboardedBefore == 0) ||
								(projectDto.getIsOnboardedToStudioPlus() == 0 && isProjectOnboardedBefore == 1)) {
							projectDto=addUserProvisionToFolders(projectDto);
						}else if(projectDto.getIsOnboardedToStudioPlus() == 1 && isProjectOnboardedBefore == 1 && projectDto.getIsExternalUser() == 1 && projectDto.getDeleted()==0) {
							FileDataVO fileDataVO = new FileDataVO();
							fileDataVO.setClientId(projectDto.getClientId());
							fileDataVO.setProjectId(projectDto.getProjectId());
							fileDataVO.setProjectName(projectDto.getProjectName());
							UserDto existingUser = projectDao.getInActiveUserByProjectId(projectDto.getProjectId());
							if((existingUser != null) && !existingUser.getEmail().equalsIgnoreCase(projectDto.getContactEmail())) {								
							removeProjectCoordinator(projectDto, fileDataVO);
							addProjectCoordinator(projectDto, fileDataVO);
							userService.deleteProjectCoordinator(projectDto.getProjectId(),existingUser.getSecurityUserId());
							}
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
						throw new Exception(msg);
					}
				} else {
					if(projectDto.getIsOnboardedToStudioPlus() == 1 && isProjectOnboardedBefore == 0) {
								throw new Exception("Client is neither Onboarded to Studio+ nor Enabled for Automation");
					}
				}
			}
			
			if(projectInfo != null) {
				if(CommonUtil.nullCheck(projectInfo.getIsEnabledForAutomation()) == 1) {
					if(CommonUtil.nullCheck(projectDto.getIsOnboardedToStudioPlus())==1 
							&& projectDto.getIsWhiteListedInIPCP()!=null && projectDto.getIsWhiteListedInIPCP()==1) {
						logger.info(projectDto.getProjectId()+" - Start White Listing on IPCP");
						Map<Integer, Integer> assessmentTypeMap=new HashMap<Integer, Integer>();
						assessmentTypeMap.put(1, 4);
						assessmentTypeMap.put(2, 5);
						IpcpResponseDto responseDto=null;
						int assesmentType=projectDto.getIpcpAssessmentType();
						
						IpcpProjectDto ipcpProjectDto=projectDao.getProjectDetailsToOnboard(projectDto.getProjectId());
						ipcpProjectDto.setProjectAssessmentType(assessmentTypeMap.get(projectDto.getIpcpAssessmentType()));
						
						responseDto=updateOnboardingDetailsToIpcp(ipcpProjectDto);
						ipcpProjectDto.setId(responseDto.getResult().getProjectId());
						ipcpProjectDto.setProjectAssessmentType(assesmentType);
						
						if(responseDto.getResult().getIsSuccess()) {
							ipcpProjectDto.setId(responseDto.getResult().getProjectId());
							projectDao.saveIpcpOnboardingDetails(ipcpProjectDto);
							logger.info(projectDto.getProjectId()+" - White Listing on IPCP completed");
						}else {
							logger.info(projectDto.getProjectId()+" - "+responseDto.getResult().getResponseMessage());
							if(!"Project already exists.".equals(responseDto.getResult().getResponseMessage())) {
								logger.info("Error contacting ipcp for whitelisting");
							}
						}
							
					}
				}else {
					if(CommonUtil.nullCheck(projectDto.getIsWhiteListedInIPCP()) == 1 && projectInfo.getIsIpcpFolderCreated() == 0 ) {
						throw new Exception("Client is not Enabled for Automation");
					}
				}
			}
			
		}else {
			logger.info("Studio Plus Properties are not configured");
		}
		
		return projectDto;
	}
	
	IpcpResponseDto updateOnboardingDetailsToIpcp(IpcpProjectDto ipcpProjectDto) throws Exception {
		logger.info("Automation Timecard Service Impl --> sendBatchTimecardsToIpcp - Entered");
		AuthResponse auth = timecardService.authenticate();
		String url = environment.getProperty("IPCP_BASE_URL")+URLConstants.UPDATE_PROJECT_WHITELISTING_ON_IPCP; 
		IpcpResponseDto responseDetails=null;
		String jsonStr="";
		ObjectMapper objectMapper=CommonUtil.mapper;
		int result=0;
		try {
			CloseableHttpClient client = HttpClients.createDefault();
			HttpPost httpPost = new HttpPost(url);
			//headers.put("Abp.TenantId", environment.getProperty("IPCP_TENANT_ID") );
			httpPost.setHeader("Accept", "*/*");
            httpPost.setHeader("Content-type", "application/json");
			httpPost.addHeader("Authorization", "Bearer " + auth.getAccessToken());
			jsonStr=objectMapper.writeValueAsString(ipcpProjectDto);
			JSONObject jsonObj = new JSONObject();
			jsonObj.put("projectDto", new JSONObject(jsonStr));
            httpPost.setEntity(new StringEntity(jsonObj.toString()));
			//System.out.println(jsonObj.toString());
            CloseableHttpResponse response = client.execute(httpPost);
			logger.info("status - "+response.getStatusLine().getStatusCode()); 
			if(response.getStatusLine().getStatusCode() == 200) {
				if(response.getEntity()!=null) {
					objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
					responseDetails=objectMapper.readValue(EntityUtils.toString(response.getEntity()), IpcpResponseDto.class);
				}
				return responseDetails;
			} else {
				throw new Exception(response.getStatusLine().getStatusCode()+"|"+response.getStatusLine().getReasonPhrase());
			}
		} catch (Exception e) {
			logger.info("Error occurred in API : updateOnboardingDetailsToIpcp\n" + e.getMessage());
					logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "
							+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}
	}
	
	@Override
	public void addProjectCoordinator(ProjectDto projectDto, FileDataVO fileDataVO) throws Exception {
    	StringBuilder message = new StringBuilder();
    	try {
    	if(projectDto.getIsExternalUser() == 1) {
			AddMemberToOrgResponse addMemberToOrgRes =  null;
			logger.info("Provision the Project Coordinator to the folder in Studio+");
			addMemberToOrgRes = studioPlusUserService.addProjectCoordinatorToOrgProcess(fileDataVO, projectDto);
			if(addMemberToOrgRes == null || addMemberToOrgRes.getErrors() != null){
				message.setLength(0);
				message.append(addMemberToOrgRes == null ? "Error contacting Studio+. 400 Error."
						: "Error while adding project coordinators to folders of the project "+projectDto.getProjectName()+" for below reason\n");
				for(int i=0; i<addMemberToOrgRes.getErrors().length; i++) {
					message.append("-  "+addMemberToOrgRes.getErrors()[i].getMessage()+"\n");
					logger.error(addMemberToOrgRes.getErrors()[i].getMessage());
				}
				throw new Exception("Error while adding project coordinators to the folders for project "+projectDto.getProjectName());
			}else {
				UserDto newUser = projectDao.getActiveUserByProjectId(projectDto.getProjectId());
				StudioPlusClientCoordinatorDto coordinator = new StudioPlusClientCoordinatorDto();
				coordinator.setFirstName(newUser.getFirstName());
				coordinator.setLastName(newUser.getLastName());
				coordinator.setEmail(newUser.getEmail());
				coordinator.setIsAdd(1);
				coordinator.setIsRemove(0);
				coordinator.setExternalUser(true);
				coordinatorService.sendEmailToCoordinators(coordinator, projectDto.getProjectName());
			    projectDao.insertStudioPlusProjectCoordinatorPermision(fileDataVO, projectDto, projectDto.getUpdateUser(), StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
			}
			
			}
    	}catch(Exception e) {
    		coordinatorService.sendErrorEmail("Error adding project coordinator to Studio+ folder", message.toString());
			throw new Exception("Error while adding coordinator to folders of the project '"+projectDto.getProjectName()+"'.");
		
    	}
    }
	@Override
	 public void removeProjectCoordinator(ProjectDto projectDto, FileDataVO fileDataVO) throws Exception {
	    	StringBuilder message = new StringBuilder();
	        try {    	
	    	RemoveMemberToOrgResponse removeProjectCoordinatorToOrgResponse =  null;
			logger.info("Remove Project Coordinator Provision to the folder in Studio+");
			removeProjectCoordinatorToOrgResponse = studioPlusUserService.removeProjectCoordinatorToOrgProcess(fileDataVO,projectDto);
			if(removeProjectCoordinatorToOrgResponse == null || removeProjectCoordinatorToOrgResponse.getErrors()!=null) {
				message.setLength(0);
				message.append(removeProjectCoordinatorToOrgResponse == null ? "Error contacting Studio+. 400 Error."
						: "Error while removing project coordinator from folders of the project "+projectDto.getProjectName()+" for below reason \n");
				for(int i=0; i<removeProjectCoordinatorToOrgResponse.getErrors().length; i++) {
					message.append("-  "+removeProjectCoordinatorToOrgResponse.getErrors()[i].getMessage()+"\n");
					logger.error(removeProjectCoordinatorToOrgResponse.getErrors()[i].getMessage());
				}
				throw new Exception("Error while removing project coordinator from the folders for project "+projectDto.getProjectName());
			}else {
				UserDto existingUser = projectDao.getInActiveUserByProjectId(projectDto.getProjectId());
				StudioPlusClientCoordinatorDto coordinator = new StudioPlusClientCoordinatorDto();
				coordinator.setFirstName(existingUser.getFirstName());
				existingUser.setLastName(existingUser.getLastName());
				coordinator.setEmail(existingUser.getEmail());
				coordinator.setIsRemove(1);
				coordinator.setIsAdd(0);
				coordinator.setExternalUser(true);
				coordinatorService.sendEmailToCoordinators(coordinator, projectDto.getProjectName());		
				projectDao.updateStudioPlusProjectCoordinatorPermision(fileDataVO,projectDto,projectDto.getUpdateUser(),StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
			}
	    	}catch(Exception e) {	    		
	    		coordinatorService.sendErrorEmail("Error removing project coordinator from Studio+ folder", message.toString());
				throw new Exception("Error while removing project coordinator from folders of the project '"+projectDto.getProjectName()+"'.");
			
	    	}
	    }
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	 public String projectServiceValidations(ProjectDto projectDto) throws Exception {
		//logger.info("ProjectServiceImpl -> projectServiceValidations");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "CapsPayOne", "Project Validations ", null);
		try {
		String message = ApplicationConstants.EMPTY_STRING;
		if(CommonUtil.nullCheck(projectDto.getClientId())==0){
			message += message.length()>0 ? " | 'Client Id' is a required field" : "'Client Id' is a required field" ;
		}
		if(StringUtils.isBlank(CommonUtil.nullCheck(projectDto.getProjectName()))){
			message += message.length()>0 ? " | 'ProjectName'project name cannot be null/empty." : "'ProjectName' project name cannot be null/empty" ;
		}
		if(projectDto.getIsTaxIncentiveProject()==null){
			message += message.length()>0 ? " | 'TaxIncentiveProject' Tax Incentive Project field cannot be null/empty." : "'TaxIncentiveProject' Tax Incentive Project field cannot be null/empty." ;
		}
		if(CommonUtil.nullCheck(projectDto.getContractTypeId())==0){
			message += message.length()>0 ? " | 'ContractTypeId' provide valid Contract Type Id." : "'ContractTypeId' provide valid Contract Type Id." ;
		}
		/*
		 * if(CommonUtil.nullCheck(projectDto.getLocationId1())<1) { message +=
		 * message.length()>0 ?
		 * " | 'You must select at least one Project Location before saving" :
		 * "'You must select at least one Project Location before saving" ; }
		 */
		if(!(CommonUtil.nullCheck(projectDto.getLocationId1())>0) && (CommonUtil.nullCheck(projectDto.getLocationName1()).equalsIgnoreCase("Georgia")|| CommonUtil.nullCheck(projectDto.getLocationName1()).equalsIgnoreCase("Louisiana"))) {
			message += message.length()>0 ? " | 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information." : "'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information." ;
		}
		if(!(CommonUtil.nullCheck(projectDto.getLocationId2())>0) && (CommonUtil.nullCheck(projectDto.getLocationName2()).equals("Georgia")|| CommonUtil.nullCheck(projectDto.getLocationName2()).equals("Louisiana"))) {
			message += message.length()>0 ? " | 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information." : "'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information." ;
		}
		if(!(CommonUtil.nullCheck(projectDto.getLocationId3())>0) && (CommonUtil.nullCheck(projectDto.getLocationName3()).equals("Georgia")|| CommonUtil.nullCheck(projectDto.getLocationName3()).equals("Louisiana"))) {
			message += message.length()>0 ? " | 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information." : "'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information." ;
		}
		if(!(CommonUtil.nullCheck(projectDto.getLocationId4())>0) && (CommonUtil.nullCheck(projectDto.getLocationName4()).equals("Georgia")|| CommonUtil.nullCheck(projectDto.getLocationName4()).equals("Louisiana"))) {
			message += message.length()>0 ? " | 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information." : "'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information." ;
		}
		if((CommonUtil.nullCheck(projectDto.getLocationId1())==0)&&((CommonUtil.nullCheck(projectDto.getLocationId2())>0)||(CommonUtil.nullCheck(projectDto.getLocationId3())>0)||(CommonUtil.nullCheck(projectDto.getLocationId4())>0))){
			message += message.length()>0 ? " | 'You must enter Project Locations without any gaps" : "'You must enter Project Locations without any gaps" ;
		}
		// comparision 1 & 2
		if(!"".equals(CommonUtil.nullCheck(projectDto.getLocationId1()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationId2()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip2())) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip1()))){
			if((CommonUtil.nullCheck(projectDto.getLocationId1())+"").equals(CommonUtil.nullCheck(projectDto.getLocationId2()+"")) && CommonUtil.nullCheck(projectDto.getLocationZip2()).equals(CommonUtil.nullCheck(projectDto.getLocationZip1()))){
				message += message.length()>0 ? " | 'You must not enter duplicate Project Locations" : "'You must not enter duplicate Project Locations" ;
			}
			
		}
				//comparision 1&3
		if(!"".equals(CommonUtil.nullCheck(projectDto.getLocationId1()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationId3()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip1())) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip3()))){
			if((CommonUtil.nullCheck(projectDto.getLocationId1()+"").equals(CommonUtil.nullCheck(projectDto.getLocationId3()+"")) && CommonUtil.nullCheck(projectDto.getLocationZip1()).equals(CommonUtil.nullCheck(projectDto.getLocationZip3())))){
				message += message.length()>0 ? " | 'You must not enter duplicate Project Locations" : "'You must not enter duplicate Project Locations" ;
			}
			
		}
		
				//comparision 1&4
		if(!"".equals(CommonUtil.nullCheck(projectDto.getLocationId1()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationId4()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip1())) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip4()))){
			if(CommonUtil.nullCheck(projectDto.getLocationId1()+"").equals(CommonUtil.nullCheck(projectDto.getLocationId4()+"")) && CommonUtil.nullCheck(projectDto.getLocationZip1()).equals(CommonUtil.nullCheck(projectDto.getLocationZip4()))){
				message += message.length()>0 ? " | 'You must not enter duplicate Project Locations" : "'You must not enter duplicate Project Locations" ;
			}
			
		}
		
				//comparision 2&3
		if(!"".equals(CommonUtil.nullCheck(projectDto.getLocationId2()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationId3()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip2())) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip2()))){
			if(CommonUtil.nullCheck(projectDto.getLocationId2()+"").equals( CommonUtil.nullCheck(projectDto.getLocationId3()+"")) && CommonUtil.nullCheck(projectDto.getLocationZip2()).equals(CommonUtil.nullCheck(projectDto.getLocationZip3()))){
				message += message.length()>0 ? " | 'You must not enter duplicate Project Locations" : "'You must not enter duplicate Project Locations" ;
			}
			
		}
		
				//comparision 2&4
		if(!"".equals(CommonUtil.nullCheck(projectDto.getLocationId2()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationId4()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip2())) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip4()))){
			if(CommonUtil.nullCheck(projectDto.getLocationId2()+"").equals(CommonUtil.nullCheck(projectDto.getLocationId4()+"")) && CommonUtil.nullCheck(projectDto.getLocationZip2()).equals(CommonUtil.nullCheck(projectDto.getLocationZip4()))){
				message += message.length()>0 ? " | 'You must not enter duplicate Project Locations" : "'You must not enter duplicate Project Locations" ;
			}
			
		}

				//comparision 3&4
		if(!"".equals(CommonUtil.nullCheck(projectDto.getLocationId3()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationId4()+"")) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip3())) && !"".equals(CommonUtil.nullCheck(projectDto.getLocationZip4()))){
			if(CommonUtil.nullCheck(projectDto.getLocationId3()+"").equals(CommonUtil.nullCheck(projectDto.getLocationId4()+"")) && CommonUtil.nullCheck(projectDto.getLocationZip3()).equals(CommonUtil.nullCheck(projectDto.getLocationZip4()))){
				message += message.length()>0 ? " | 'You must not enter duplicate Project Locations" : "'You must not enter duplicate Project Locations" ;
			}
			
		}

		if((CommonUtil.nullCheck(projectDto.getLocationId2())==0)&&((CommonUtil.nullCheck(projectDto.getLocationId3())>0)||(CommonUtil.nullCheck(projectDto.getLocationId4())>0))){
			message += message.length()>0 ? " | 'You must enter Project Locations without any gaps" : "'You must enter Project Locations without any gaps" ;
		}
		if((CommonUtil.nullCheck(projectDto.getLocationId3())==0)&&(CommonUtil.nullCheck(projectDto.getLocationId3())>0)){
			message += message.length()>0 ? " | 'You must enter Project Locations without any gaps" : "'You must enter Project Locations without any gaps" ;
		}	
		if((CommonUtil.nullCheck(projectDto.getLocationId1())>0)&&(CommonUtil.nullCheck(projectDto.getLocationZip1()).isEmpty())){
			message += message.length()>0 ? " | 'You must enter a zip code for each Project Location" : "'You must enter a zip code for each Project Location" ;
		}
		if((CommonUtil.nullCheck(projectDto.getLocationId2())>0)&&(CommonUtil.nullCheck(projectDto.getLocationZip2()).isEmpty())){
			message += message.length()>0 ? " | 'You must enter a zip code for each Project Location" : "'You must enter a zip code for each Project Location" ;
		}
		if((CommonUtil.nullCheck(projectDto.getLocationId3())>0)&&(CommonUtil.nullCheck(projectDto.getLocationZip3()).isEmpty())){
			message += message.length()>0 ? " | 'You must enter a zip code for each Project Location" : "'You must enter a zip code for each Project Location" ;
		}
		if((CommonUtil.nullCheck(projectDto.getLocationId4())>0)&&(CommonUtil.nullCheck(projectDto.getLocationZip4()).isEmpty())){
			message += message.length()>0 ? " | 'You must enter a zip code for each Project Location" : "'You must enter a zip code for each Project Location" ;
		}
		
		if("".equals(CommonUtil.nullCheck(projectDto.getIsExternalUser()+""))) {
			message += message.length()>0 ? " | 'IsExternalUser' cannot be null/empty " : "'IsExternalUser' cannot be null/empty" ;
		}
		if("".equals(CommonUtil.nullCheck(projectDto.getUpdateUser()+""))) {
			message += message.length()>0 ? " | 'UpdateUser' cannot be null/empty " : "'UpdateUser' cannot be null/empty" ;
		}
		/*
		 * if("".equals(CommonUtil.nullCheck(projectDto.getProjectId()+""))) { message
		 * += message.length()>0 ? " | 'ProjectId' cannot be null/empty " :
		 * "'ProjectId' cannot be null/empty" ; }
		 */
		Integer isClientUser =  projectDao.getIsClientUserId(CommonUtil.nullCheck(projectDto.getUpdateUser()));
		/*
		 * if(CommonUtil.nullCheck(isClientUser) == 0
		 * &&(projectDto.getContactEmail().length()<1)) { message += message.length()>0
		 * ? " | 'You must enter an email address for the project user" :
		 * "'You must enter an email address for the project user" ; }
		 */
		
		
		if(CommonUtil.nullCheck(projectDto.getTrackingKeySetId())<1) {
			if(CommonUtil.nullCheck(isClientUser) == 0) {
				message += message.length()>0 ? " | 'A Tracking Key set has not been defined for this client, so you cannot create a project. Please contact CAPS support" : "'A Tracking Key set has not been defined for this client, so you cannot create a project. Please contact CAPS support" ;
			}else {
				message += message.length()>0 ? " | 'You must select a Tracking Key set before saving" : "'You must select a Tracking Key set before saving" ;
			}
		}
		if(CommonUtil.nullCheck(projectDto.getReportGroupId())<1) {
			if(CommonUtil.nullCheck(isClientUser) == 0) {
			message += message.length()>0 ? " | 'A Report Group has not been defined for this client, so you cannot create a project. Please contact CAPS support" : "'A Report Group has not been defined for this client, so you cannot create a project. Please contact CAPS support" ;
			
		}else {
			message += message.length()>0 ? " | 'You must select a Report Group" : "'You must select a Report Group" ;
			}			
		}
			if(CommonUtil.nullCheck(projectDto.getDepartmentId())<1) {
				if((CommonUtil.nullCheck(isClientUser) == 0)) {
					message += message.length()>0 ? " | 'You must select a Department" : "'You must select a Department" ;
			}
		}
//		if(CommonUtil.nullCheck(projectDto.getIsOnboardedToStudioPlus())==1) {
//			if((CommonUtil.nullCheck(projectDto.getIsWhiteListedInIPCP())==0 ||CommonUtil.nullCheck(projectDto.getIsWhiteListedInIPCP())!=0 )&& projectDto.getIsExternalUser()==1){
//				message += message.length()>0 ? " | 'Please select both Onboard To IPCP & Assessment Type" : "'Please select both Onboard To IPCP & Assessment Type" ;
//			}
//		}
			
		
		
		if("".equals(CommonUtil.nullCheck(projectDto.getDeleted()+""))) {
			message += message.length()>0 ? " | 'Deleted' cannot be null/empty " : "'Deleted' cannot be null/empty" ;
		}
		return message;
	}catch(Exception e) {
		 commonDao.saveAPILog(methodName, "CapsPayOne", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
		 throw e;
	}
		
}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public List<ProjectCoordinatorResponse> saveOrUpdateProjectUser(List<SecurityUserDto> projectCoordinatorList) throws Exception {
		List<ProjectCoordinatorResponse>  responseListVo = new ArrayList<ProjectCoordinatorResponse>();	
		Integer projectUserCount = projectDao.getProjectUserCount(projectCoordinatorList.get(0).getProjectId());
		projectUserCount += 1;
		
		if(projectCoordinatorList.size()==2) {
			if(projectCoordinatorList.get(0).getEmail().equalsIgnoreCase(projectCoordinatorList.get(1).getEmail())) {
				throw new Exception("EmailId cannot be duplicated.") ;
			}
		}
			for(SecurityUserDto projectUser : projectCoordinatorList) {
				ProjectCoordinatorResponse responseVo = new ProjectCoordinatorResponse();
				try {
					String projectCoordinatorValidations =ApplicationConstants.EMPTY_STRING;
					projectCoordinatorValidations= projectService.projectCoordinatorValidations(projectUser);
					  if(!ApplicationConstants.EMPTY_STRING.equals(projectCoordinatorValidations)) { 
						  throw new Exception(projectCoordinatorValidations);
					  }
					Integer duplicateEmail = userDao.isDuplicateProjectCoordinator(projectUser.getEmail(), projectUser.getProjectId());
					if(CommonUtil.nullCheck(duplicateEmail)==0) {
						throw new Exception("User Already exists");
					}
					SecurityUserDto securityUserDto = new SecurityUserDto();
					Map<String,String> result = projectDao.getUserIdPrefix(projectUser.getProjectId());
					String prefix = result.get("userIdPrefix");
					if(projectUser.getClientId() == null) {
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
					securityUserDto.setSecurityUserId(projectUser.getSecurityUserId());
					securityUserDto.setUserId(prefix +projectUser.getProjectId());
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
					securityUserDto.setUpdateCount(0);
					securityUserDto.setDeleted(0);
					securityUserDto.setUpdateUser(projectUser.getUpdateUser());
					securityUserDto.setIsExternalUser(1);
					List<UserRolesMappingDto> userRolesMappingList = new ArrayList<UserRolesMappingDto>();
					UserRolesMappingDto userRoles = new UserRolesMappingDto();
					userRoles.setSecurityRoleId(7);
					userRoles.setUpdateCount(0);
					userRoles.setUpdateUser(projectUser.getUpdateUser());
					userRolesMappingList.add(userRoles);

					securityUserDto.setUserRolesMappingDtoList(userRolesMappingList);
						
					securityUserDto = userService.saveOrUpdateUserRoles(securityUserDto);
				
					if(securityUserDto.getSecurityUserId() != null &&  securityUserDto.getSecurityUserId() > 0) {
						responseVo.setIsSuccess(1);
						responseVo.setMessage("Project Coordinator added successfully");
						responseVo.setEmail(securityUserDto.getEmail());
					}else if(securityUserDto.getMessage() != null && !securityUserDto.getMessage().isEmpty() ) {
						responseVo.setIsSuccess(0);
						responseVo.setMessage(securityUserDto.getMessage());
						responseVo.setEmail(securityUserDto.getEmail());
					}

					responseListVo.add(responseVo);
					projectUserCount += 1;
				}catch(Exception e) {
					responseVo.setIsSuccess(0);
					responseVo.setMessage(e.getMessage());
					responseVo.setEmail(projectUser.getEmail());
					responseListVo.add(responseVo);
					projectUserCount += 1;
				}
			}
		return responseListVo;
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	 public String projectCoordinatorValidations(SecurityUserDto projectUser) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "CapsPayOne", "project Coordinator Validations ", null);
		String message = ApplicationConstants.EMPTY_STRING;
		if(StringUtils.isBlank(projectUser.getEmail())){
			message += message.length()>0 ? " | 'Email' is a required field" : "'Email' is a required field" ;
		}else if (!Pattern.matches(ApplicationConstants.Us_Email_REGEX, projectUser.getEmail().trim())) {
			message += message.length()>0 ? " | 'Email' can accept only characters A-Z , '-' , '.' '&'and ' '  '''  '\"' This field should be an email address in the format \"user@example.com" : "'Email' can accept only characters A-Z , '-' , '.' '&'and ' '  '''  '\"' This field should be an email address in the format \"user@example.com" ;
		}
		if(StringUtils.isBlank(projectUser.getFirstName())) {
			message += message.length()>0 ? " | 'firstName' is a required field" : "'firstName' is a required field" ;
		}else if (!Pattern.matches("^[-_a-zA-Z.\\-']+(\\s+[-_a-zA-Z.\\-']+)*$", projectUser.getFirstName().trim())) {
			message += message.length()>0 ? " | 'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
		}
		if(StringUtils.isBlank(projectUser.getLastName())){
			message += message.length()>0 ? " | 'lastName' is a required field" : "'lastName' is a required field" ;
		}else if (!Pattern.matches("^[-_a-zA-Z.\\-']+(\\s+[-_a-zA-Z.\\-']+)*$", projectUser.getLastName().trim())) {
			message += message.length()>0 ? " | 'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
		}
		if (!Pattern.matches(ApplicationConstants.PhoneNumber_REGEX, projectUser.getPhone().trim())) {
			message += message.length()>0 ? " | 'PhoneNumber' can accept only Numbers of 0-9 " : " 'PhoneNumber' can accept only Numbers of 0-9 " ;
		}
		/*
		 * if(CommonUtil.nullCheck(projectUser.getProjectId())==0){ message +=
		 * message.length()>0 ? " | 'ProjectId' is a required field" :
		 * "'ProjectId' is a required field" ; }
		 * if("".equals(CommonUtil.nullCheck(projectUser.getIsActive()+""))) { message
		 * += message.length()>0 ? " | 'IsActive' cannot be null/empty " :
		 * "'IsActive' cannot be null/empty" ; }
		 * if("".equals(CommonUtil.nullCheck(projectUser.getDeleted()+""))) { message +=
		 * message.length()>0 ? " | 'Deleted' cannot be null/empty " :
		 * "'Deleted' cannot be null/empty" ; }
		 */
		
		return message;
	}
}
