package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectLocationDto;

public interface ProjectLocationService {
	
	List<ProjectLocationDto> getProjectLocationList(Long projectId, Integer isExternalUser) throws Exception;

	ProjectLocationDto saveOrUpdateProjectLocation(ProjectLocationDto projectLocationDto) throws Exception;
}
