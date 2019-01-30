package com.capspay.dto.timecard;

import java.io.Serializable;

public class HomeStateDto implements Serializable {

	private static final long serialVersionUID = -9084810446613531184L;
	
	private Integer projectLocationId;
	private String employeeLocation;
	private String errorMessage;
	
	public Integer getProjectLocationId() {
		return projectLocationId;
	}
	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}
	public String getEmployeeLocation() {
		return employeeLocation;
	}
	public void setEmployeeLocation(String employeeLocation) {
		this.employeeLocation = employeeLocation;
	}
	public String getErrorMessage() {
		return errorMessage;
	}
	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}
}
