package com.capspay.dto.eor;

import java.io.Serializable;

public class ConsolidateDto implements Serializable {

	private static final long serialVersionUID = 441423458113217102L;
    
	private String batchId;
	private String batchType;
	private String batchDescription;
	private String batchStatus;
	private String workStartDate;
	private String clientId;
	private String clientName;
	private String officeId;
	private String officeInvoiceId;
	private String officeName;
	private String projectId;
	private String projectName;
	private String noOfTimecards;
	private String notes;
	private String clientParentId;
	private String clientParentName;
	private String clientBillingPoolId;
	private String billingPoolName;
	private String updateCount;
	private String wageBasePerClient;
	private Integer offsetRecordCount;
	private Integer reportGroupId;
	private String ProjectType;

	private Integer isPaySheetPerTimecard;

	private String batchCheckPrintDate;

	public String getBatchId() {
		return batchId;
	}

	public void setBatchId(String batchId) {
		this.batchId = batchId;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public String getBatchDescription() {
		return batchDescription;
	}

	public void setBatchDescription(String batchDescription) {
		this.batchDescription = batchDescription;
	}

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getClientId() {
		return clientId;
	}

	public void setClientId(String clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getOfficeId() {
		return officeId;
	}

	public void setOfficeId(String officeId) {
		this.officeId = officeId;
	}

	public String getOfficeInvoiceId() {
		return officeInvoiceId;
	}

	public void setOfficeInvoiceId(String officeInvoiceId) {
		this.officeInvoiceId = officeInvoiceId;
	}

	public String getOfficeName() {
		return officeName;
	}

	public void setOfficeName(String officeName) {
		this.officeName = officeName;
	}

	public String getProjectId() {
		return projectId;
	}

	public void setProjectId(String projectId) {
		this.projectId = projectId;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public String getNoOfTimecards() {
		return noOfTimecards;
	}

	public void setNoOfTimecards(String noOfTimecards) {
		this.noOfTimecards = noOfTimecards;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public String getClientParentId() {
		return clientParentId;
	}

	public void setClientParentId(String clientParentId) {
		this.clientParentId = clientParentId;
	}

	public String getClientParentName() {
		return clientParentName;
	}

	public void setClientParentName(String clientParentName) {
		this.clientParentName = clientParentName;
	}

	public String getClientBillingPoolId() {
		return clientBillingPoolId;
	}

	public void setClientBillingPoolId(String clientBillingPoolId) {
		this.clientBillingPoolId = clientBillingPoolId;
	}

	public String getBillingPoolName() {
		return billingPoolName;
	}

	public void setBillingPoolName(String billingPoolName) {
		this.billingPoolName = billingPoolName;
	}

	public String getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(String updateCount) {
		this.updateCount = updateCount;
	}

	public String getWageBasePerClient() {
		return wageBasePerClient;
	}

	public void setWageBasePerClient(String wageBasePerClient) {
		this.wageBasePerClient = wageBasePerClient;
	}

	public Integer getOffsetRecordCount() {
		return offsetRecordCount;
	}

	public void setOffsetRecordCount(Integer offsetRecordCount) {
		this.offsetRecordCount = offsetRecordCount;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public String getProjectType() {
		return ProjectType;
	}

	public void setProjectType(String projectType) {
		ProjectType = projectType;
	}

	public Integer getIsPaySheetPerTimecard() {
		return isPaySheetPerTimecard;
	}

	public void setIsPaySheetPerTimecard(Integer isPaySheetPerTimecard) {
		this.isPaySheetPerTimecard = isPaySheetPerTimecard;
	}

	public String getBatchCheckPrintDate() {
		return batchCheckPrintDate;
	}

	public void setBatchCheckPrintDate(String batchCheckPrintDate) {
		this.batchCheckPrintDate = batchCheckPrintDate;
	}
}
