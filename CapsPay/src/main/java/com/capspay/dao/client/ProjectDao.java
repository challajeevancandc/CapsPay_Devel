package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.model.client.Project;

public interface ProjectDao {
 
	List<ProjectHeaderComboDto> getProjectHeaderComboList(final Long clientId, final Long projectId);
	
	List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(final Long clientId);
	
	List<Object[]> getCurrentProjectDetailByProjectId(final Long projectId);
	
	List<ProjectDto> getProjectList(Long clientId);
	
	Project saveOrUpdateProject(Project project);
	
}
