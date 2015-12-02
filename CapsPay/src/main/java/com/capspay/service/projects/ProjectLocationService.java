package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.projects.ProjectLocationDto;

public interface ProjectLocationService {
	
	List<ProjectLocationDto> getProjectLocationList(Long projectId, Integer isExternalUser, boolean isCopyLocations, Integer updateUser) throws Exception;

	ProjectLocationDto saveOrUpdateProjectLocation(ProjectLocationDto projectLocationDto) throws Exception;
	
	List<LocationComboDto> getClientWorkLocationList(Long clientId, Integer isExternalUser) throws Exception;
}
