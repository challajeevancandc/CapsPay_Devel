package com.capspay.dao.client.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.*;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.eor.EorRecordDto;
import com.capspay.dto.eor.EorSearchRequestDto;
import com.capspay.dto.projects.MporOtApprovalStatusDto;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.utils.CommonUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.client.IpcpProjectDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.ProjectsSubDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.combo.TkOneSearchDto;
import com.capspay.dto.combo.TrackingkeysDto;
import com.capspay.dto.common.ProjectSettingResponseDto;
import com.capspay.dto.eor.SearchProjectEmployeeDto;
import com.capspay.model.client.Project;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/**
 * DB layer for cl_project(Projects) table
 * 
 * @author svangara
 * 
 */

@Repository
public class ProjectDaoImpl implements ProjectDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Autowired
	 private SqlSessionTemplate rptSessionTemplate;

	@Autowired
	private CommonDao commonDao;

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;

	@Override
	public List<ProjectHeaderComboDto> getProjectHeaderComboList(final Integer clientId, final Integer projectId, final Integer isClientUser, final String projectName) {
		logger.info("ProjectDaoImpl -> getProjectHeaderComboList");
		List<ProjectHeaderComboDto> projectHeaderComboDto = new ArrayList<ProjectHeaderComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("isClientUser", isClientUser);
		params.put("projectName", projectName);
		try {
			if (isClientUser == null || isClientUser == 0) {
				projectHeaderComboDto = sessionTemplate.selectList("projectHeaderComboSqlMap.getProjectHeaderComboList", params);
			} else {
				projectHeaderComboDto = sessionTemplate.selectList("projectHeaderComboSqlMap.getExternalProjectHeaderComboList", params);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return projectHeaderComboDto;
	}

	@Override
	public List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(final Integer clientId) {
		logger.info("ProjectDaoImpl -> getRecentProjectListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDto = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDto = sessionTemplate.selectList("projectHeaderComboSqlMap.getRecentProjectHeaderComboListByClientId", clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return projectHeaderComboDto;
	}

	@Override
	public List<ProjectHeaderComboDto> getCurrentProjectDetailByProjectId(final Integer projectId) {
		logger.info("ProjectDaoImpl -> getCurrentProjectDetailByProjectId");
		return sessionTemplate.selectList("projectHeaderComboSqlMap.getCurrentProjectDetailByProjectId", projectId);
	}
	
	@Override
	public List<ProjectDto> getProjectList(Integer clientId, Integer projectId, Integer page, Integer startIndex, String sortParams, String filterParams) {
		logger.info("ProjectDaoImpl -> getProjectList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("startIndex", startIndex); //Offset
		params.put("sortParams", sortParams);
		params.put("filterParams", filterParams);
		//params.put("page", page);
		return sessionTemplate.selectList("projectSqlMap.getProjectList", params);
	}
	
	@Override
	public List<ProjectDto> getExternalProjectList(Integer clientId, Integer projectId, Integer page, Integer startIndex, String sortParams, String filterParams) {
		logger.info("ProjectDaoImpl -> getExternalProjectList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("startIndex", startIndex); //Offset
		params.put("sortParams", sortParams);
		params.put("filterParams", filterParams);
		//params.put("page", page);
		return sessionTemplate.selectList("projectSqlMap.getExternalProjectList", params);
	}
	
	@Override
	public Project saveOrUpdateProject(Project project) {
		logger.info("ProjectDaoIpml -> saveOrUpdateProject");
		project = entityManager.merge(project);
		return project;
	}
	
	@Override
	public String checkForDuplicateProjectName(Integer clientId, String projectName, Integer projectId) {
		logger.info("ProjectDaoIpml -> checkForDuplicateProjectName");
		String idCheck = EMPTY_STRING;
		if (projectId == null) {
			projectId = 0;
		}
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("projectName", projectName);
		parameterMap.put("projectId", projectId);
		idCheck = sessionTemplate.selectOne("projectSqlMap.checkForDuplicateProjectName", parameterMap);
		if (idCheck != null)
			idCheck = idCheck.toString();
		return idCheck;
	}
	
	@Override
	public String checkForDuplicateJobNumber(Integer clientId, String jobNumber, Integer projectId) {
		logger.info("ProjectDaoIpml -> checkForDuplicateJobNumber");
		String idCheck = EMPTY_STRING;
		if (projectId == null) {
			projectId = 0;
		}
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("jobNumber", jobNumber);
		parameterMap.put("projectId", projectId);
		idCheck = sessionTemplate.selectOne("projectSqlMap.checkForDuplicateJobNumber", parameterMap);
		if (idCheck != null)
			idCheck = idCheck.toString();
		return idCheck;
	}
	
	@Override
	public String checkProjectInUse(Integer projectId) {
		logger.info("ProjectDaoIpml -> checkProjectInUse");
		String inUse = EMPTY_STRING;
		inUse = sessionTemplate.selectOne("projectSqlMap.checkProjectInUse", projectId);
		if (inUse != null)
			inUse = inUse.toString();
		return inUse;
	}
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void updateProjectOrgDetails(Integer projectId, Integer projectOrgId) {
		Project project= commonDao.getEntityById(Project.class, projectId);
		project.setProjectOrgId(projectOrgId);
		project.setUpdateDatetime(new Date());
		//	project.setUpdateCount(project.getUpdateCount()+1);
		entityManager.merge(project);
	}
	@Override
	public Integer turnOffPmLogOn(Integer projectId) {
		logger.info("ProjectDaoIpml -> turnOffPmLogOn");
		return sessionTemplate.update("projectSqlMap.turnOffPmLogOn", projectId);
	}
	
	@Override
	public String getProjectNameById(Integer projectId) {
		Project proj = entityManager.getReference(Project.class, projectId);
		return proj.getProjectName();
	}
	
	@Override
	public ProjectInfoVO getProjectNameByIdFromXml(Integer projectId) {
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		ProjectInfoVO projectName = sessionTemplate.selectOne("projectSqlMap.getProjectNameByIdFromXml", param);
		return projectName;
	}
	
	@Override
	public Integer getProjectOrgIdById(Integer projectId) {
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		Integer projectOrgId = sessionTemplate.selectOne("projectSqlMap.getProjectOrgIdById", param);
		return projectOrgId;
	}
	
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public Integer isSentToGLProject(Integer projectId, Integer prevContractTypeId) {
		logger.info("projectDaoImpl -> isSentToGLProject");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("prevContractTypeId", prevContractTypeId);
		return sessionTemplate.selectOne("projectSqlMap.isSentToGLProject", params);
	}
	
	@Override
	public Integer getProjectOrgEditsIdById(Integer projectId) {
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		Integer projectOrgEditsId = sessionTemplate.selectOne("projectSqlMap.getProjectOrgEditsIdById", param);
		return projectOrgEditsId;
	}
	
	@Override
	public void updateProjectOrgEditsDetails(Integer projectId, Integer projectOrgEditsId) {
		logger.info("ClientDaoImpl -> updateProjectOrgEditsDetails");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		param.put("projectOrgEditsId", projectOrgEditsId);
		sessionTemplate.update("projectSqlMap.updateProjectOrgEditsDetails",param);
	}
	
	@Override
	public Integer getProjectOrgInvoicesIdById(Integer projectId) {
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		Integer projectOrgInvoicesId = sessionTemplate.selectOne("projectSqlMap.getProjectOrgInvoicesIdById", param);
		return projectOrgInvoicesId;
	}
	
	@Override
	public void updateProjectOrgInvoicesDetails(Integer projectId, Integer projectOrgInvoicesId) {
		logger.info("ClientDaoImpl -> updateProjectOrgInvoicesDetails");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		param.put("projectOrgInvoicesId", projectOrgInvoicesId);
		sessionTemplate.update("projectSqlMap.updateProjectOrgInvoicesDetails",param);
	}
	
	@Override
	public void updateStudioPlusOrgStatus(Integer projectId, int status) {
		logger.info("ClientDaoImpl -> updateStudioPlusOrgStatus");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		param.put("status", status);
		sessionTemplate.update("projectSqlMap.updateStudioPlusOrgStatus",param);
	}
	
	@Override
	public void updateStudioPlusOrgStatusforProjects(String projectIds, int status) {
		logger.info("ClientDaoImpl -> updateStudioPlusOrgStatusforProjects");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectIds", projectIds);
		param.put("status", status);
		sessionTemplate.update("projectSqlMap.updateStudioPlusOrgStatusforProjects", param);
	}
	
	@Override
	public void updateStudioPlusOrgStatusForClient(Integer clientId, int status) {
		logger.info("ClientDaoImpl -> updateStudioPlusOrgStatusForClient");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("clientId", clientId);
		param.put("status", status);
		sessionTemplate.update("projectSqlMap.updateStudioPlusOrgStatusForClient",param);
	}
	
	@Override
	public Integer getUpdateCount (Integer clientId) {
		logger.info("ClientDaoImpl -> getUpdateCount");
		return sessionTemplate.selectOne("projectSqlMap.getUpdateCount", clientId);
	}
	
	@Override
	public List<StudioPlusClientCoordinatorDto> getStudioPlusProjectUserPermisionList(Integer clientId, Integer projectId) {
		logger.info("projectDaoImpl -> getStudioPlusProjectUserPermisionList");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("clientId", clientId);
		param.put("projectId", projectId);
		return sessionTemplate.selectList("projectSqlMap.getStudioPlusProjectUserPermisionList", param);
	}
	
	public void updateCoordinatorsOnProject(Integer clientId, int status) {
		logger.info("projectDaoImpl -> updateStudioPlusOrgStatusForClient");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("clientId", clientId);
		param.put("status", status);
		sessionTemplate.update("projectSqlMap.updateStudioPlusOrgStatusForClient",param);
	}
	
	@Override
	public IpcpProjectDto getProjectDetailsToOnboard(Integer projectId) {
		logger.info("projectDaoImpl -> getProjectDetailsToOnboard");
		return sessionTemplate.selectOne("projectSqlMap.getProjectDetailsToOnboard", projectId);
	}
	
	@Override
	public void saveIpcpOnboardingDetails(IpcpProjectDto projectDto) {
		logger.info("projectDaoImpl -> saveIpcpOnboardingDetails");
//		Map<String, Object> param = new HashMap<String, Object>();
//		param.put("projectId", projectDto.getProjectNumber());
//		param.put("assessmentType", projectDto.getProjectAssessmentType());
//		param.put("ipcpProjectId", projectDto.getId()!=null ? projectDto.getId() : 0);
//		sessionTemplate.update("projectSqlMap.saveIpcpOnboardingDetails", param);


		Project project = new Project();
		project = commonDao.getEntityById(Project.class, projectDto.getProjectNumber());
		project.setIpcpAssessmentType(projectDto.getProjectAssessmentType());
		project.setIpcpProjectId( projectDto.getId()!=null ? projectDto.getId() : 0);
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
		entityManager.merge(project);
	}
	
	@Override
	public Integer getIsOnboardedToStudioPlusByClientId(Integer clientId){
		logger.info("projectDaoImpl -> getIsOnboardedToStudioPlusByClientId");
		return sessionTemplate.selectOne("projectSqlMap.getIsOnboardedToStudioPlusByClientId", clientId);
	}
	
	@Override
	public List<ProjectsSubDto> projectDtoList(Integer clientId,Integer projectId,Integer isExternalUser){
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("clientId", clientId);
		param.put("projectId", projectId);
		param.put("isExternalUser",isExternalUser);
		return externalRSessionTemplate.selectList("projectSqlMap.projectDtoList",param);
	}

	@Override
	public Map<String, Object> checkProjectId(Integer projectId) {
		Map<String, Object> projectDetails = new HashMap<String, Object>();
		projectDetails = externalRSessionTemplate.selectOne("projectSqlMap.checkProjectId", projectId);
		if (projectDetails != null){
			if("true".equalsIgnoreCase(projectDetails.get("isActive").toString()) || "false".equalsIgnoreCase(projectDetails.get("isActive").toString())){
				projectDetails.replace("isActive", ((Boolean) projectDetails.get("isActive")).equals(true) ? 1 : 0);
			}
		}
		return projectDetails;
	}

	@Override
	public void updateProject(Integer projectId,Integer isActive,Integer updateUser){
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		param.put("isActive", isActive);
		param.put("updateUser",updateUser);
		sessionTemplate.update("projectSqlMap.updateProject",param);
	}
	
	@Override
	public Integer validateContractTypeId(Integer clientId,Integer contractTypeId,Integer projectId) {
		logger.info("ContractDaoImpl -> getContractComboList");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("contractTypeId", contractTypeId);
		parameterMap.put("projectId", projectId);
		return sessionTemplate.selectOne("contractSqlMap.validateContractTypeId",parameterMap);
	}

	@Override
	public Integer getIsLatestContractType(Integer projectId) {
		logger.info("projectDaoImpl -> getIsLatestContractType");
		return sessionTemplate.selectOne("projectSqlMap.getIsLatestContractType", projectId);
	}

	@Override   
	public Integer checkClientId(Integer clientId) {
		return sessionTemplate.selectOne("projectSqlMap.checkClientId", clientId);
	}
	@Override
	public void updateContactInfo(String contactName, String contactEmail, String contactPhone, Integer projectId){
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("contactName", contactName);
		param.put("contactEmail", contactEmail);
		param.put("contactPhone", contactPhone);
		param.put("projectId", projectId);
		
		sessionTemplate.update("projectSqlMap.updateContactInfo", param);
	}

	@Override   
	public Integer getProjectUserCount(Integer projetId) {
		return sessionTemplate.selectOne("projectSqlMap.getProjectUserCount", projetId);
	}

	@Override
	public Map<String,String> getUserIdPrefix(Integer projetId) {
		return  sessionTemplate.selectOne("projectSqlMap.getUserIdPrefix", projetId);
	}
	
	@Override
	public Integer getAllowDuplicateJobPermission (Integer updateUser, Integer secId) {
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("updateUser", updateUser);
		param.put("secId", secId);
		Integer result = sessionTemplate.selectOne("projectSqlMap.getAllowDuplicateJobPermission", param);
		return  result;
	}
	
	@Override
	public void deleteProjectByProjectId(Integer projectId, Integer updateUser) throws Exception{
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		param.put("updateUser",updateUser);
		sessionTemplate.update("projectSqlMap.deleteProjectByProjectId",param);	
	}
	
	@Override
	public TrackingkeysDto getTrackingKeyDetailsByParam(Integer projectId) {
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		return externalRSessionTemplate.selectOne("projectSqlMap.getTrackingKeyDetailsByParam",param);
	}
	
	@Override
	public String getContractTypeByProjectId(Integer projectId) {
		return externalRSessionTemplate.selectOne("projectSqlMap.getContractTypeByProjectId",projectId);
	}
	
	@Override
	public ProjectSettingResponseDto getProjectSettingByProjectId(Integer projectId) {
		return externalRSessionTemplate.selectOne("projectSqlMap.getProjectSettingByProjectId",projectId);
		}
	
	@Override
	public List<Map<String, Object>> getProjectEmpolyeeList(SearchProjectEmployeeDto searchProjectEmployeeDto) {

		Map<String, Object> param = new HashMap<String, Object>();
		param.put("clientId", searchProjectEmployeeDto.getClientId());
		param.put("projectId", searchProjectEmployeeDto.getProjectId());
		param.put("firstName", searchProjectEmployeeDto.getFirstName());
		param.put("lastName", searchProjectEmployeeDto.getLastName());
		param.put("ssn", searchProjectEmployeeDto.getSsn());
		param.put("last4ssn", searchProjectEmployeeDto.getLast4ssn());
		return rptSessionTemplate.selectList("projectSqlMap.getProjectEmpolyeeList",param);
	
	}

	@Override
	public Map<String, Object> getClientDetailsByProjectId(Integer projectId) {
		return externalRSessionTemplate.selectOne("projectSqlMap.getClientDetailsByProjectId",projectId);
		}
	
	@Override
	public Map<String, Integer> getProjectInput(Integer projectId, Integer projectLocationId,Integer unionLocalId) throws Exception {
		Map<String,Integer> paramsObject = new HashMap<String,Integer>();
		paramsObject.put("projectId", projectId);
		paramsObject.put("projectLocationId", projectLocationId);
		paramsObject.put("unionLocalId", unionLocalId);
		Map<String,Integer> map = externalRSessionTemplate.selectOne("projectSqlMap.getProjectInput", paramsObject);
								
		return map;
	}

	@Override
	public Map<String,Object> getProjectDetailsByBatchId(Long batchId) {
		return sessionTemplate.selectOne("projectSqlMap.getProjectDetailsByBatchId",batchId);
	}
	
	@Override
	public List<TkOneSearchDto> getCostCodeByParam(Integer projectId,String tk1Value,String searchString){
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("projectId", projectId);
		param.put("tk1Value","".equals(tk1Value)?null: tk1Value);
		param.put("searchString","".equals(searchString)?null: "%"+searchString+"%");
		return externalRSessionTemplate.selectList("projectSqlMap.getCostCodeByParam",param);
	}

	@Override
	public Map<String,Object> getProjectDetailsByProjectId(Integer projectId) {
		return externalRSessionTemplate.selectOne("projectSqlMap.getProjectDetailsByProjectId",projectId);
	}

	@Override
	public Integer isAllowProjectCreationOnExtPortal(Integer clientId) {
		return sessionTemplate.selectOne("projectSqlMap.isAllowProjectCreationOnExtPortal",clientId);
	}

	@Override
	public FileDataVO getProjectFMSOrgDetailsByProjectId(Integer projectId) {
		FileDataVO	fileDataVO=null;
		fileDataVO = sessionTemplate.selectOne("projectSqlMap.getProjectFMSOrgDetailsByProjectId",projectId);
		if(fileDataVO==null){
			fileDataVO = sessionTemplate.selectOne("projectSqlMap.getDeletedProjectFMSOrgDetailsByProjectId",projectId);
		}
		return fileDataVO;
	}

	@Override
	public List<Map<String,Object>> getProjectDetailsList() {
		return sessionTemplate.selectList("projectSqlMap.getProjectDetailsList");
	}

	@Override
	public Integer isFPSProject(Integer projectId) {
		logger.info("projectDaoImpl -> isFPSProject projectId : "+projectId);
		return sessionTemplate.selectOne("projectSqlMap.isFPSProject", projectId);
	}

    @Override
    public Integer existsFPSProjectsByClientId(Integer clientId) {
        return sessionTemplate.selectOne("projectSqlMap.existsFPSProjectsByClientId", clientId);
    }

    public List<Map<String, Object>> getAllProjects(Integer clientId, String prodCo, String prodNumber) throws Exception {
		logger.info("projectDaoImpl -> getAllProjects clientId : "+clientId+" prodCo : "+prodCo+" prodNumber : "+prodNumber);
		Map<String, Object> param = new LinkedHashMap<>();
		param.put("clientId", clientId);
		param.put("prodCo", prodCo);
		param.put("prodNumber", prodNumber);
		return sessionTemplate.selectList("projectSqlMap.getAllProjects", param);
	}

	public List<Map<String, Object>> getProjectDetailsByParams(Integer clientId, String searchString) throws Exception{
		Map<String, Object> param = new LinkedHashMap<>();
		param.put("clientId", clientId);
		param.put("searchString", (searchString!=null && searchString.length()>45)? searchString.substring(0, 45):searchString);
		return sessionTemplate.selectList("projectSqlMap.getProjectDetailsByParams", param);
	}

	public List<Map<String, Object>> getCostCodesByEOR(Integer eorId,String costCode,String description) throws Exception {
		logger.info("projectDaoImpl -> getCostCodesByEOR eorId : "+eorId);
		Map<String, Object> param = new LinkedHashMap<>();
		param.put("eorId", eorId);
		param.put("costCode", costCode);
		param.put("description", description);
		return sessionTemplate.selectList("projectSqlMap.getCostCodeDetailsByEOR", param);
	}

	public List<Map<String, Object>> getCostCodes(Integer projectId,String costCode,String description) throws Exception {
		logger.info("projectDaoImpl -> getCostCodes projectId : "+projectId+" costCode : "+costCode+" description : "+description);
		Map<String, Object> param = new LinkedHashMap<>();
		param.put("projectId", projectId);
		param.put("costCode", costCode);
		param.put("description", description);
		return sessionTemplate.selectList("projectSqlMap.getCostCodeDetails", param);
	}

	@Override
	public List<Long> getBatchesByProjectId(Long projectId) {
		return sessionTemplate.selectList("projectSqlMap.getBatchIdsByProjectId", projectId);
	}

	@Override
	public Long getBatchIsFinalized(Long batchId) {
		return sessionTemplate.selectOne("projectSqlMap.getBatchIsFinalized", batchId);
	}

	@Override
	public List<EorRecordDto> getEorRecordList(EorSearchRequestDto eorSearchRequestDto) throws Exception {
		Map<String, Object> param = new HashMap<>();
		param.put("clientId", eorSearchRequestDto.getClientId());
		param.put("search", eorSearchRequestDto.getSearch());
		param.put("offset", eorSearchRequestDto.getOffset());
		param.put("rows", eorSearchRequestDto.getRows());

		if (logger.isInfoEnabled()) {
			logger.info("Executing getEorRecordList query with clientId={}, offset={}, rows={}",
					eorSearchRequestDto.getClientId(),
					eorSearchRequestDto.getOffset(),
					eorSearchRequestDto.getRows());
		}

		if (logger.isDebugEnabled()) {
			logger.debug("Query parameters: {}", param);
		}

		List<EorRecordDto> result = externalRSessionTemplate.selectList("projectSqlMap.getEorRecordList", param);

		if (logger.isInfoEnabled()) {
			logger.info("Retrieved {} EOR records for clientId={}",
					result != null ? result.size() : 0,
					eorSearchRequestDto.getClientId());
		}

		return result;
	}

	@Override
	public Integer getIsStandardTimeData(Integer clientId) {
		return sessionTemplate.selectOne("projectSqlMap.getIsStandardTimeData", clientId);
	}

	@Override
	public MporOtApprovalStatusDto isLineProducerAndMpApproved(Integer clientId, Integer projectId) {
		Map<String, Object> param = new HashMap<>();
		param.put("clientId", clientId);
		param.put("projectId", projectId);
		return sessionTemplate.selectOne("projectSqlMap.isLineProducerAndMpApproved", param);
	}

	@Override
	public Map<String, Object> getClientAndProjectFMSOrgDetails(Integer projectId){
		Map<String, Object> fmsPOrgDetails = null;
		fmsPOrgDetails =sessionTemplate.selectOne("projectSqlMap.getClientAndProjectFMSOrgDetails", projectId);
		return fmsPOrgDetails;
	}
	
}