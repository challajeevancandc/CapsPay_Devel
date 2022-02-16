package com.capspay.dto.timecard;

public class AutomationInput {
	
	private String payrollInputStr;
	private String project;
	private String packageTrackingId;
	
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

}
