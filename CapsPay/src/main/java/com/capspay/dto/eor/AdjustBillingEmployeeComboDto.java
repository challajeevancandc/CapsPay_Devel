package com.capspay.dto.eor;

import java.io.Serializable;

public class AdjustBillingEmployeeComboDto implements Serializable {

	private static final long serialVersionUID = 3506979387036973578L;

	private Integer eorEmployeeId;
	private String employeeDescription;

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getEmployeeDescription() {
		return employeeDescription;
	}

	public void setEmployeeDescription(String employeeDescription) {
		this.employeeDescription = employeeDescription;
	}

}
