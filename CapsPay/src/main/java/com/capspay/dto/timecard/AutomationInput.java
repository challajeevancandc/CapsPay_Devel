package com.capspay.dto.timecard;

public class AutomationInput {
	
	private String payrollInputStr;
	private String project;
	private String packageTrackingId;
	private String source;
	private Long payrollInputId;

	public AutomationInput() {}

	public String getPayrollInputStr() {
		return payrollInputStr;
	}

	public void setPayrollInputStr(String payrollInputStr) {
		this.payrollInputStr = payrollInputStr;
	}

	public String getProject() {
		return project;
	}

	public void setProject(String project) {
		this.project = project;
	}

	public String getPackageTrackingId() {
		return packageTrackingId;
	}

	public void setPackageTrackingId(String packageTrackingId) {
		this.packageTrackingId = packageTrackingId;
	}

	public Long getPayrollInputId() {
		return payrollInputId;
	}

	public void setPayrollInputId(Long payrollInputId) {
		this.payrollInputId = payrollInputId;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

}
