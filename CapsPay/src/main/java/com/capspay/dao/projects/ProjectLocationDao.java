package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.model.projects.ProjectLocation;

public interface ProjectLocationDao {

	List<ProjectLocationDto> getProjectLocationList(Long projectId, Integer isExternalUser);

	ProjectLocation saveOrUpdateProjectLocation(ProjectLocation projectLocation);

	void insertAllLocations(Long projectId, Integer updateUser);

	List<LocationComboDto> getClientWorkLocationList(Long clientId, Integer isExternalUser);

	Integer checkIsExistingZip(Long projectId, String zip, Long projectLocationId);

}
