package com.capspay.dao.client;

import java.util.List;
import java.util.Map;

import com.capspay.dto.client.IpcpProjectDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.ProjectsSubDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.combo.TkOneSearchDto;
import com.capspay.dto.combo.TrackingkeysDto;
import com.capspay.dto.common.ProjectSettingResponseDto;
import com.capspay.dto.eor.EorRecordDto;
import com.capspay.dto.eor.EorSearchRequestDto;
import com.capspay.dto.eor.SearchProjectEmployeeDto;
import com.capspay.dto.projects.MporOtApprovalStatusDto;
import com.capspay.model.client.Project;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;

public interface ProjectDao {
 
	List<ProjectHeaderComboDto> getProjectHeaderComboList(final Integer clientId, final Integer projectId, final Integer isClientUser, final String projectName);
	
	List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(final Integer clientId);
	
	List<ProjectHeaderComboDto> getCurrentProjectDetailByProjectId(final Integer projectId);
	
	List<ProjectDto> getProjectList(Integer clientId, Integer projectId, Integer page, Integer startIndex, String sortParams, String filterParams);
	
	List<ProjectDto> getExternalProjectList(Integer clientId, Integer projectId, Integer page, Integer startIndex, String sortParams, String filterParams);
	
	Project saveOrUpdateProject(Project project);
	
	String checkForDuplicateProjectName(Integer clientId, String projectName, Integer projectId);
	
	String checkForDuplicateJobNumber(Integer clientId, String jobNumber, Integer projectId);
	
	String checkProjectInUse(Integer projectId);
	
	Integer turnOffPmLogOn(final Integer projectId);

	String getProjectNameById(Integer projectId);

	Integer isSentToGLProject(Integer projectId, Integer prevContractTypeId);
	
	void updateProjectOrgDetails(Integer projectId, Integer projectOrgId);

	ProjectInfoVO getProjectNameByIdFromXml(Integer projectId);

	Integer getProjectOrgIdById(Integer projectId);

	Integer getProjectOrgEditsIdById(Integer projectId);

	void updateProjectOrgEditsDetails(Integer projectId, Integer projectOrgEditsId);

	Integer getProjectOrgInvoicesIdById(Integer projectId);
	
	void updateProjectOrgInvoicesDetails(Integer projectId, Integer projectOrgInvoicesId);

	void updateStudioPlusOrgStatus(Integer projectId, int status);

	void updateStudioPlusOrgStatusForClient(Integer clientId, int status);
	
	void updateStudioPlusOrgStatusforProjects(String projectIds, int status);
	
	Integer getUpdateCount (Integer clientId);
	
	List<StudioPlusClientCoordinatorDto> getStudioPlusProjectUserPermisionList(Integer clientId, Integer projectId);
	
	IpcpProjectDto getProjectDetailsToOnboard(Integer projectId);
	
	void saveIpcpOnboardingDetails(IpcpProjectDto projectDto);
	
	Integer getIsOnboardedToStudioPlusByClientId(Integer clientId);
	
	List<ProjectsSubDto> projectDtoList(Integer clientId, Integer projectId, Integer isExternalUser);
	
	Map<String, Object> checkProjectId(Integer projectId);
	
	void updateProject(Integer projectId,Integer isActive,Integer updateUser) throws Exception;
	
	Integer validateContractTypeId(Integer clientId, Integer contractTypeId, Integer projectId);
	
	Integer getIsLatestContractType(Integer projectId);
	
	Integer checkClientId(Integer ClientId);
	
	void updateContactInfo(String contactName, String contactEmail, String contactPhone, Integer projectId);
	
	Integer getProjectUserCount(Integer projetId);
	
	Map<String, String> getUserIdPrefix(Integer clientId);
	Integer getAllowDuplicateJobPermission(Integer updateUser, Integer secId);
	void deleteProjectByProjectId(Integer projectId, Integer updateUser) throws Exception;

	TrackingkeysDto getTrackingKeyDetailsByParam(Integer projectId);

	String getContractTypeByProjectId(Integer projectId);

	ProjectSettingResponseDto getProjectSettingByProjectId(Integer projectId);

	List<Map<String, Object>> getProjectEmpolyeeList(SearchProjectEmployeeDto searchProjectEmployeeDto);

	Map<String, Object> getClientDetailsByProjectId(Integer projectId);
	
	Map<String,Integer> getProjectInput(Integer projectId, Integer projectLocationId,Integer unionLocalId) throws Exception;

	Map<String,Object> getProjectDetailsByBatchId(Long batchId);

	List<TkOneSearchDto> getCostCodeByParam(Integer projectId,String tk1Value,String searchString);

	Map<String,Object> getProjectDetailsByProjectId(Integer projectId);

	Integer isAllowProjectCreationOnExtPortal(Integer clientId);

	FileDataVO getProjectFMSOrgDetailsByProjectId(Integer projectId);

	List<Map<String,Object>> getProjectDetailsList();

	Integer isFPSProject(Integer projectId);

    Integer existsFPSProjectsByClientId(Integer clientId);

	List<Map<String, Object>> getAllProjects(Integer clientId,String prodCo,String prodNumber) throws Exception;

	List<Map<String, Object>> getProjectDetailsByParams(Integer clientId, String searchString) throws Exception;

	List<Map<String, Object>> getCostCodesByEOR(Integer eorId,String costCode,String description) throws Exception;

	List<Map<String, Object>> getCostCodes(Integer projectId,String costCode,String description) throws Exception;

    List<Long> getBatchesByProjectId(Long projectId);

    Long getBatchIsFinalized(Long batchId);

	List<EorRecordDto> getEorRecordList(EorSearchRequestDto eorSearchRequestDto) throws Exception;

	public Integer getIsStandardTimeData(Integer clientId);

	MporOtApprovalStatusDto isLineProducerAndMpApproved(Integer clientId, Integer projectId);

	Map<String, Object> getClientAndProjectFMSOrgDetails(Integer projectId);
	
}
