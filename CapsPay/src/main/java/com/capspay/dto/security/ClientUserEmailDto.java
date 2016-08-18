package com.capspay.dto.security;

import java.io.Serializable;

public class ClientUserEmailDto implements Serializable {

	private static final long serialVersionUID = 5265253032279573695L;

	private String clientName;
	private String clientEmail;
	private String projectName;
	private String projectEmail;
	private Integer clienId;
	private Integer projectId;


	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getClientEmail() {
		return clientEmail;
	}

	public void setClientEmail(String clientEmail) {
		this.clientEmail = clientEmail;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public String getProjectEmail() {
		return projectEmail;
	}

	public void setProjectEmail(String projectEmail) {
		this.projectEmail = projectEmail;
	}

	public Integer getClienId() {
		return clienId;
	}

	public void setClienId(Integer clienId) {
		this.clienId = clienId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

}
