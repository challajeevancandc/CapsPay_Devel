package com.capspay.dto.inquiry;

import java.io.Serializable;

public class ProjectInquiryDto implements Serializable {

	private static final long serialVersionUID = -1392502248422575873L;

	private Integer projectId;
	private String projectName;
	private String contractType;

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}
}
