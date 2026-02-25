package com.capspay.service.client;

import java.util.List;
import java.util.Map;

import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.common.ProjectCoordinatorResponse;
import com.capspay.dto.common.ProjectSettingResponseDto;

import com.capspay.dto.eor.EorRecordDto;
import com.capspay.dto.eor.EorSearchRequestDto;
import com.capspay.dto.projects.LocationDto;
import com.capspay.dto.projects.MporOtApprovalStatusDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;

public interface ProjectService {

	List<ProjectHeaderComboDto> getProjectHeaderComboList(final Integer clientId, final Integer projectId, final Integer isClientUser, final String projectName) throws Exception;

	List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(final Integer clientId) throws Exception;

	List<ProjectHeaderComboDto> getCurrentProjectDetailByProjectId(final Integer projectId) throws Exception;

	List<ProjectDto> getProjectList(Integer clientId, Integer projectId, Integer isExternalUser, Integer page, Integer startIndex, String sortColumn, String sortOrder, String filter) throws Exception;

	ProjectDto saveOrUpdateProject(ProjectDto projectDto) throws Exception;

	Integer turnOffPmLogOn(final Integer projectId);

	Integer isSentToGLProject(Integer projectId, Integer prevContractTypeId) throws Exception;

	ProjectDto createFolderOnStusioPlus(ProjectDto projectDto, ProjectInfoVO projectInfo, int isNewProject) throws Exception;

	ProjectDto addUserProvisionToFolders(ProjectDto projectDto) throws Exception;

	ProjectDto onboardProjectToStudioPlus(ProjectDto projectDto, int isNewProject) throws Exception;

	public String projectValidations(ProjectDto projectDto) throws Exception;

	public String projectCoordinatorValidations(SecurityUserDto projectUser) throws Exception;

	public List<ProjectCoordinatorResponse> saveOrUpdateProjectUser(List<SecurityUserDto> projectUser) throws Exception;

	String deleteProject(Integer projectId, Integer updateUser, String source) throws Exception;

	ProjectSettingResponseDto getProjectSettingByProjectId(Integer projectId);

	String saveOrUpdateProject(ProjectDto projectDto, List<SecurityUserDto> projectUser, List<LocationDto> projectLocationList) throws Exception;

	String saveOrUpdateProject(ProjectDto projectDto,List<SecurityUserDto> projectUser,List<LocationDto> projectLocationList, String requestSource) throws Exception;

	ProjectDto setProjectDefaultValues(ProjectDto projectDto) throws Exception;

	List<Map<String, Object>> getProjectDetailsList() throws Exception;

	List<Map<String, Object>> getAllProjects(Integer clientId, String prodCo, String prodNumber) throws Exception;

	List<Map<String, Object>> getProjectDetailsByParams(Integer clientId, String searchString) throws Exception;

	List<Map<String, Object>> getCostCodesByEOR(Integer eorId, String costCode, String description) throws Exception;

	List<Map<String, Object>> getCostCodes(Integer projectId,String costCode,String description) throws Exception;

    void updateTaxFrequenciesForTimecardsAndBatches(Long projectId, String taxFrequency) throws Exception;

	List<EorRecordDto> getEorRecordList(EorSearchRequestDto eorSearchRequestDto) throws Exception;

	public Integer getIsStandardTimeData(Integer clientId);

	MporOtApprovalStatusDto isLineProducerAndMpApproved(Integer clientId, Integer projectId);

	Map<String, Object> getClientAndProjectFMSOrgDetails(Integer projectId);
	
}
