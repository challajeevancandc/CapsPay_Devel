package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.common.ProjectLocationResponse;
import com.capspay.dto.projects.ProjectLocationDataDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.symmetry.ste.STEException;
import java.util.Map;

public interface ProjectLocationService {
	
	List<ProjectLocationDto> getProjectLocationList(Integer projectId, Integer isExternalUser, boolean isCopyLocations, Integer updateUser) throws Exception;

	ProjectLocationDto saveOrUpdateProjectLocation(ProjectLocationDto projectLocationDto) throws Exception;
	
	List<LocationComboDto> getClientWorkLocationList(Integer clientId, Integer contractTypeId,Integer isExternalUser) throws Exception;
	
	List<ProjectLocationComboDto> getProjectLocationComboList(Integer projectId, Integer isExternalUser) throws Exception;

	List<ProjectLocationDto> getProjectWorkLocationComboList(Integer projectId, Integer isExternalUser) throws Exception;

	String getGeocodeByZip(String zipCode);

	AddressVerificationData getSymmetryAddress(AddressVerificationData avd) throws STEException;
	
	List<ProjectLocationDto> getProjectLocationData(String state) throws Exception;

	ProjectLocationDto saveOrUpdateProjectLocationApi(ProjectLocationDto projectLocationListDto) throws Exception;
	
	String projectLocationValidations(ProjectLocationDto projectLocation, Integer isExternalUser) throws Exception;

	List<ProjectLocationResponse> saveOrUpdateProjectLocations(ProjectLocationDataDto projectLocationDtoList) throws Exception;

	void addAllLocationAsProjectLocation (Integer projectId, Integer updateUser, String source) throws Exception;

	List<Map<String,Object>> getProjectLocationsByParams(Integer projectId, String searchString) throws Exception;

	ProjectLocationDto getProjectLocationByProjectLocationId(Integer projectLocationId, Integer projectId, String locationCode, String zip) throws Exception;

	List<ProjectLocationDto> getProjectLocationByParams(Integer projectId, String zipCode, String city, String state) throws Exception;

	List<Map<String, Object>> getZipAndLocationByCityAndState(String city, String state) throws Exception;

    ProjectLocationDto getLocationDetailsByZipAndContractId(String zip, Integer contractId);
}
