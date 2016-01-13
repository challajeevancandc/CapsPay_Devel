package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.projects.ProjectLocationDto;

public interface ProjectLocationService {
	
	List<ProjectLocationDto> getProjectLocationList(Integer projectId, Integer isExternalUser, boolean isCopyLocations, Integer updateUser) throws Exception;

	ProjectLocationDto saveOrUpdateProjectLocation(ProjectLocationDto projectLocationDto) throws Exception;
	
	List<LocationComboDto> getClientWorkLocationList(Integer clientId, Integer isExternalUser) throws Exception;
	
	List<ProjectLocationComboDto> getProjectLocationComboList(Integer projectId) throws Exception;

	List<ProjectLocationDto> getProjectWorkLocationComboList(Integer projectId, Integer isExternalUser) throws Exception;
}
