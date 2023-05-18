package com.capspay.dto.common;

import java.util.List;

public class ProjectResponse {
	
	private Integer isSuccess;
	private String message;
	private Integer projectId;
	
	private List<ProjectLocationResponse> projectLocationResponseList;
	private List<ProjectCoordinatorResponse> projectCoordinatorResponseList;
	public Integer getIsSuccess() {
		return isSuccess;
	}
	public void setIsSuccess(Integer isSuccess) {
		this.isSuccess = isSuccess;
	}
	public String getMessage() {
		return message;
	}
	public void setMessage(String message) {
		this.message = message;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	public List<ProjectLocationResponse> getProjectLocationResponseList() {
		return projectLocationResponseList;
	}
	public void setProjectLocationResponseList(List<ProjectLocationResponse> projectLocationResponseList) {
		this.projectLocationResponseList = projectLocationResponseList;
	}
	public List<ProjectCoordinatorResponse> getProjectCoordinatorResponseList() {
		return projectCoordinatorResponseList;
	}
	public void setProjectCoordinatorResponseList(List<ProjectCoordinatorResponse> projectCoordinatorResponseList) {
		this.projectCoordinatorResponseList = projectCoordinatorResponseList;
	}
}
