package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;

public interface ProjectService {
	
	List<ProjectHeaderComboDto> getProjectHeaderComboList(final Long clientId, final Long projectId) throws Exception;
	
	List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(final Long clientId) throws Exception;
	
	List<ProjectHeaderComboDto> getCurrentProjectDetailByProjectId(final Long projectId) throws Exception;
	
	List<ProjectDto> getProjectList(Long clientId) throws Exception;
	
	ProjectDto saveOrUpdateProject(ProjectDto projectDto) throws Exception;
}
