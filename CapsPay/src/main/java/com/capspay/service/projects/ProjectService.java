package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.combo.ProjectHeaderComboDto;

public interface ProjectService {
	
	List<ProjectHeaderComboDto> getProjectHeaderComboList(final Long clientId, final Long projectId) throws Exception;
	
	List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(final Long clientId) throws Exception;
	
	List<Object[]> getCurrentProjectDetailByProjectId(final Long projectId) throws Exception;
	
	
}
