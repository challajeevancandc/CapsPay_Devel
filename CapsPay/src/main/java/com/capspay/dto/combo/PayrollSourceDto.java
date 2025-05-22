package com.capspay.dto.combo;

import java.io.Serializable;

public class PayrollSourceDto implements Serializable {

	private static final long serialVersionUID = 882163160581732846L;

	private Integer payrollSourceId;
	private String payrollSource;
	private Integer isActive = 0;

	public Integer getPayrollSourceId() {
		return payrollSourceId;
	}

	public void setPayrollSourceId(Integer payrollSourceId) {
		this.payrollSourceId = payrollSourceId;
	}

	public String getPayrollSource() {
		return payrollSource;
	}

	public void setPayrollSource(String payrollSource) {
		this.payrollSource = payrollSource;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}
}