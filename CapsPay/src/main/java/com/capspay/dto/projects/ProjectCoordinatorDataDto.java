package com.capspay.dto.projects;

import java.util.List;

public class ProjectCoordinatorDataDto {
	private Integer projectId;
	private String source;
	private Integer updateUser;
	
	private List<CoordinatorDto> coordinatorList;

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

	public List<CoordinatorDto> getCoordinatorList() {
		return coordinatorList;
	}

	public void setCoordinatorList(List<CoordinatorDto> coordinatorList) {
		this.coordinatorList = coordinatorList;
	}

	
}
