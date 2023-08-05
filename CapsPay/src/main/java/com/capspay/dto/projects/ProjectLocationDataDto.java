package com.capspay.dto.projects;

import java.util.List;


public class ProjectLocationDataDto 
{
	private Integer projectId;
	private String source;
	private Integer updateUser;
	private Integer isExternalUser;
	
	List<LocationDto> locationList;
	
	
	
	public List<LocationDto> getLocationList() {
		return locationList;
	}
	public void setLocationList(List<LocationDto> locationList) {
		this.locationList = locationList;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	public String getSource() {
		return source;
	}
	public void setSource(String source) {
		this.source = source;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public Integer getIsExternalUser() {
		return isExternalUser;
	}
	public void setIsExternalUser(Integer isExternalUser) {
		this.isExternalUser = isExternalUser;
	}
	
}
