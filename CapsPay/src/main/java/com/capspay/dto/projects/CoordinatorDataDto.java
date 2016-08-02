package com.capspay.dto.projects;

import java.io.Serializable;

public class CoordinatorDataDto implements Serializable {

	private static final long serialVersionUID = 6157484434310543402L;
	
	private String clientCoOrdinaterEmail;	
	private String customerNumber;	
	private String projectName;
	
	public String getClientCoOrdinaterEmail() {
		return clientCoOrdinaterEmail;
	}
	public void setClientCoOrdinaterEmail(String clientCoOrdinaterEmail) {
		this.clientCoOrdinaterEmail = clientCoOrdinaterEmail;
	}
	public String getCustomerNumber() {
		return customerNumber;
	}
	public void setCustomerNumber(String customerNumber) {
		this.customerNumber = customerNumber;
	}
	public String getProjectName() {
		return projectName;
	}
	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}
	
}
