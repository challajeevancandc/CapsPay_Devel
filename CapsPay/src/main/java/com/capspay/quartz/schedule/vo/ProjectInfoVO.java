package com.capspay.quartz.schedule.vo;

import java.io.Serializable;

public class ProjectInfoVO implements Serializable {
	
	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	private String projectName;
	
	private Integer projectId;
	
	private Integer isStudioPlusFolderCreated;
	
	private Integer projectOrgId;
	
	private Integer IsStudioPlusClientFolderCreated;
	
	private String clientName;
	
	private Integer clientId;
	
	private Integer clientOrgId;
	
	private String diskFormat;
	
	private Integer isEnabledForAutomation;
	
	private Integer isIpcpFolderCreated;
	
	private String parentClientName;
	
	private Integer parentClientId;
	
	private Integer parentClientOrgId;

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Integer getIsStudioPlusFolderCreated() {
		return isStudioPlusFolderCreated;
	}

	public void setIsStudioPlusFolderCreated(Integer isStudioPlusFolderCreated) {
		this.isStudioPlusFolderCreated = isStudioPlusFolderCreated;
	}

	public Integer getProjectOrgId() {
		return projectOrgId;
	}

	public void setProjectOrgId(Integer projectOrgId) {
		this.projectOrgId = projectOrgId;
	}

	public Integer getIsStudioPlusClientFolderCreated() {
		return IsStudioPlusClientFolderCreated;
	}

	public void setIsStudioPlusClientFolderCreated(Integer isStudioPlusClientFolderCreated) {
		IsStudioPlusClientFolderCreated = isStudioPlusClientFolderCreated;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public Integer getClientOrgId() {
		return clientOrgId;
	}

	public void setClientOrgId(Integer clientOrgId) {
		this.clientOrgId = clientOrgId;
	}

	public String getDiskFormat() {
		return diskFormat;
	}

	public void setDiskFormat(String diskFormat) {
		this.diskFormat = diskFormat;
	}

	public Integer getIsEnabledForAutomation() {
		return isEnabledForAutomation;
	}

	public void setIsEnabledForAutomation(Integer isEnabledForAutomation) {
		this.isEnabledForAutomation = isEnabledForAutomation;
	}

	public Integer getIsIpcpFolderCreated() {
		return isIpcpFolderCreated;
	}

	public void setIsIpcpFolderCreated(Integer isIpcpFolderCreated) {
		this.isIpcpFolderCreated = isIpcpFolderCreated;
	}

	public String getParentClientName() {
		return parentClientName;
	}

	public void setParentClientName(String parentClientName) {
		this.parentClientName = parentClientName;
	}

	public Integer getParentClientOrgId() {
		return parentClientOrgId;
	}

	public void setParentClientOrgId(Integer parentClientOrgId) {
		this.parentClientOrgId = parentClientOrgId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getParentClientId() {
		return parentClientId;
	}

	public void setParentClientId(Integer parentClientId) {
		this.parentClientId = parentClientId;
	}

}
