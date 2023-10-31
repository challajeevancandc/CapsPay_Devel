package com.capspay.dto.eor;

public class SearchProjectEmployeeDto {
	private String ssn;
	private Integer projectId;
	private String lastName;
	private String firstName;
	private String last4ssn;
	private Integer clientId;
	public String getSsn() {
		return ssn;
	}
	public void setSsn(String ssn) {
		this.ssn = ssn;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	public String getLastName() {
		return lastName;
	}
	public void setLastName(String lastName) {
		this.lastName = lastName;
	}
	public String getFirstName() {
		return firstName;
	}
	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}
	public String getLast4ssn() {
		return last4ssn;
	}
	public void setLast4ssn(String last4ssn) {
		this.last4ssn = last4ssn;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}
}
