package com.capspay.dto.timecard;

public class AutomationInput {
	
	private String payrollInputStr;
	private String project;
	private String packageTrackingId;
	private Integer source;
	private Long payrollInputId;
	private Integer payrollInputType;
	private Integer ipcpUser;
	private String emptyFileKey;
	private String comments;
	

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

	public Integer getSource() {
		return source;
	}

	public void setSource(Integer source) {
		this.source = source;
	}

	public Integer getPayrollInputType() {
		return payrollInputType;
	}

	public void setPayrollInputType(Integer payrollInputType) {
		this.payrollInputType = payrollInputType;
	}

	public Integer getIpcpUser() {
		return ipcpUser;
	}

	public void setIpcpUser(Integer ipcpUser) {
		this.ipcpUser = ipcpUser;
	}

	public String getEmptyFileKey() {
		return emptyFileKey;
	}

	public void setEmptyFileKey(String emptyFileKey) {
		this.emptyFileKey = emptyFileKey;
	}

	public String getComments() {
		return comments;
	}

	public void setComments(String comments) {
		this.comments = comments;
	}
}
