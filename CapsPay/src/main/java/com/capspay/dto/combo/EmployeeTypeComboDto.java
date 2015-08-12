package com.capspay.dto.combo;

import java.io.Serializable;

public class EmployeeTypeComboDto implements Serializable {

	private static final long serialVersionUID = 7187553376157352627L;

	private Long id;
	private String employeeType;
	private String description;
	private Integer isCorp;
	private Integer allowFedW4Override;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsCorp() {
		return isCorp;
	}

	public void setIsCorp(Integer isCorp) {
		this.isCorp = isCorp;
	}

	public Integer getAllowFedW4Override() {
		return allowFedW4Override;
	}

	public void setAllowFedW4Override(Integer allowFedW4Override) {
		this.allowFedW4Override = allowFedW4Override;
	}

}
