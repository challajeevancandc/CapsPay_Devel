package com.capspay.dto.combo;

import java.io.Serializable;

public class EmployeeTypeComboDto implements Serializable {

	private static final long serialVersionUID = 7187553376157352627L;

	private Integer employeeTypeId;
	private String employeeType;
	private String employeeTypeDescription;
	private Integer isCorporation;
	private Integer allowFedW4Override;

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public String getEmployeeType() {
		return employeeType;
	}
	
	public String getEmployeeTypeDescription() {
		return employeeTypeDescription;
	}

	public void setEmployeeTypeDescription(String employeeTypeDescription) {
		this.employeeTypeDescription = employeeTypeDescription;
	}
	
	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public Integer getIsCorporation() {
		return isCorporation;
	}

	public void setIsCorporation(Integer isCorporation) {
		this.isCorporation = isCorporation;
	}

	public Integer getAllowFedW4Override() {
		return allowFedW4Override;
	}

	public void setAllowFedW4Override(Integer allowFedW4Override) {
		this.allowFedW4Override = allowFedW4Override;
	}

}
