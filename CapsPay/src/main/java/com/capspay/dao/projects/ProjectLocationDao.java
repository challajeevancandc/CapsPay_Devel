package com.capspay.dao.projects;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.projects.CoordinatorDataDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.model.projects.ProjectLocation;

public interface ProjectLocationDao {

	ProjectLocation findById(Integer id);

	List<ProjectLocationDto> getProjectLocationList(Integer projectId, Integer isExternalUser);	
	ProjectLocation saveOrUpdateProjectLocation(ProjectLocation projectLocation);

	void insertAllLocations(Integer projectId, Integer updateUser, String source);

	List<LocationComboDto> getClientWorkLocationList(Integer clientId,Integer contractTypeId, Integer isExternalUser);

	Integer checkIsExistingZip(Integer projectId, String zip, Integer projectLocationId);

	List<ProjectLocationComboDto> getProjectLocationComboList(Integer projectId, Integer isExternalUser);

	List<ProjectLocationDto> getProjectWorkLocationComboList(Integer projectId, Integer isExternalUser);

	String getGeoCodeByProjectLocationId(int projectLocationId);

	String getSymmetryGeoCode(String zipCode);
	
	List<CoordinatorDataDto> getClientCoOrdinatorEmailsByProjectId(Integer projectId); 
	
	List<ProjectLocationDto> getProjectLocationData(String state);

	ProjectLocation saveOrUpdateProjectLocationApi(ProjectLocation projectLocation);
	
	Map<String, String> getProjectLocationId(Integer projectId, String zip, Integer locationId);
	
	Integer IsProjectLocationInUse(Integer projectLocationId, Integer isExternalUser);

	Integer isLocationAvailable(Integer projectId, Integer locationId, Integer isExternalUser);
	
	List<ProjectLocationDto> getProjectLocationList(Integer projectId,Integer projectLocationId, Integer isExternalUser);
	
	ProjectLocationDto getProjectLocationMapping(Integer projectId,Integer locationId,Integer isExternalUser);
	
	void deleteProjectLocationDetails(Integer projectLocationId, Integer deleted, Integer userId);

	Integer isProjectLocationAvaliable (Integer projectId, Integer projectlocationId);

	List<Map<String,Object>> getProjectLocationsByParams(Integer projectId,String searchString);

	ProjectLocationDto getProjectLocationByProjectLocationId(Integer projectLocationId, Integer projectId, String locationCode, String zip) throws Exception;

	List<ProjectLocationDto> getProjectLocationByParams(Integer projectId, String zipCode, String city, String state) throws Exception;

	List<Map<String, Object>> getZipAndLocationByCityAndState(String city, String state) throws Exception;

    ProjectLocationDto getLocationDetailsByZipAndContractId(String zip, Integer contractId);
}
