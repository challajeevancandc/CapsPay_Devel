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
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.eor.SearchProjectEmployeeDto;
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

	void updateProjectOrgDetails(Integer projectId, Integer projectOrgId);

	ProjectInfoVO getProjectNameByIdFromXml(Integer projectId);

	Integer isSentToGLProject(Integer projectId, Integer prevContractTypeId);

	Integer getProjectOrgIdById(Integer projectId);

	Integer getProjectOrgEditsIdById(Integer projectId);

	void updateProjectOrgEditsDetails(Integer projectId, Integer projectOrgEditsId);

	Integer getProjectOrgInvoicesIdById(Integer projectId);
	
	void updateProjectOrgInvoicesDetails(Integer projectId, Integer projectOrgInvoicesId);

	void updateStudioPlusOrgStatus(Integer projectId, int status);

	void updateStudioPlusOrgStatusForClient(Integer clientId, int status);
	
	void updateStudioPlusOrgStatusforProjects(String projectIds, int status);
	
	public Integer getUpdateCount (Integer clientId);
	
	List<StudioPlusClientCoordinatorDto> getStudioPlusProjectUserPermisionList(Integer clientId, Integer projectId);
	
	IpcpProjectDto getProjectDetailsToOnboard(Integer projectId);
	
	void saveIpcpOnboardingDetails(IpcpProjectDto projectDto);
	
	public Integer getIsOnboardedToStudioPlusByClientId(Integer clientId);
	
	Integer getIsClientUserId(Integer UpdatedUser);

	Map<String, String> getUserIdPrefix(Integer clientId);

	Integer getAllowDuplicateJobPermission(Integer updateUser, Integer secId);

	Integer getProjectUserCount(Integer projetId);

	void updateContactInfo(String contactName, String contactEmail, String contactPhone, Integer projectId);
	
	Integer checkClientId(Integer ClientId);

	Map<String, Object> checkProjectId(Integer projectId);

	Integer getIsLatestContractType(Integer projectId);
	
	Integer getProjectUpdateCount(Integer projectId);
	void updateProject(Integer projectId,Integer isActive,Integer updateUser) throws Exception;

	List<ProjectsSubDto> projectDtoList(Integer clientId, Integer projectId, Integer isExternalUser);
	
	TrackingkeysDto getTrackingKeyDetailsByParam(Integer projectId);
	
	List<Map<String, Object>> getProjectEmpolyeeList(SearchProjectEmployeeDto searchProjectEmployeeDto);
	
	Map<String,Integer> getProjectInput(Integer projectId, Integer projectLocationId,Integer unionLocalId) throws Exception;

	List<TkOneSearchDto> getCostCodeByParam(Integer projectId,String tk1Value,String searchString);
	
	ProjectSettingResponseDto getProjectSettingByProjectId(Integer projectId);
	
	void deleteProjectByProjectId(Integer projectId, Integer updateUser) throws Exception;

	Map<String, Object> getClientDetailsByProjectId(Integer projectId);

	String getContractTypeByProjectId(Integer projectId);

	Map<String,Object> getProjectDetailsByBatchId(Long batchId);

	Map<String,Object> getProjectDetailsByProjectId(Integer projectId);

	public Integer isAllowProjectCreationOnExtPortal(Integer clientId);

	public FileDataVO getProjectFMSOrgDetailsByProjectId(Integer projectId);

	List<Map<String,Object>> getProjectDetailsList();
}
