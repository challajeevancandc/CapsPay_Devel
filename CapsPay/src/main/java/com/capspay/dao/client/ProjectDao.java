package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.model.client.Project;

public interface ProjectDao {
 
	List<ProjectHeaderComboDto> getProjectHeaderComboList(final Long clientId, final Long projectId);
	
	List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(final Long clientId);
	
	List<ProjectHeaderComboDto> getCurrentProjectDetailByProjectId(final Long projectId);
	
	List<ProjectDto> getProjectList(Long clientId);
	
	Project saveOrUpdateProject(Project project);
	
	String checkForDuplicateProjectName(Long clientId, String projectName, Long projectId);
	
	String checkForDuplicateJobNumber(Long clientId, String jobNumber, Long projectId);
	
	void insertProjectDefaults(Long projectId, Long updateUser);
	
	String checkProjectInUse(Long projectId);
}
