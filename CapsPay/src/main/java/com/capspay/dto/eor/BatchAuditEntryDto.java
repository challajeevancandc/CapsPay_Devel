package com.capspay.dto.eor;

public class BatchAuditEntryDto {

	private String batchHelper;
	private Integer officeId;
	private Integer clientId;
	private String clientName;	
	private String projectName;
	private String projectNumber;	
	private Integer projectId;
	private Long invoiceGroupId;
	private String batchList;
	private String payDate;
	private String amcustomerNumber;
	private Integer projectOrgId;
	private Integer clientOrgId;
	private Integer clientParentOrgId;
	private Integer clientParentId;
	private Long invoiceNumber;
	private Long batchId;
	private String invoiceDate;
	private String parentClientName;
	private String officeName;
	private Integer reportGroupId;
	private String batchEntryRpName;
	
	public String getParentClientName() {
		return parentClientName;
	}

	public void setParentClientName(String parentClientName) {
		this.parentClientName = parentClientName;
	}

	public String getParentClientId() {
		return parentClientId;
	}

	public void setParentClientId(String parentClientId) {
		this.parentClientId = parentClientId;
	}

	private String parentClientId;

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}
	public Integer getProjectId() {
		
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getBatchList() {
		return batchList;
	}

	public void setBatchList(String batchList) {
		this.batchList = batchList;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}


	public String getAmcustomerNumber() {
		return amcustomerNumber;
	}

	public void setAmcustomerNumber(String amcustomerNumber) {
		this.amcustomerNumber = amcustomerNumber;
	}

	public Integer getProjectOrgId() {
		return projectOrgId;
	}

	public void setProjectOrgId(Integer projectOrgId) {
		this.projectOrgId = projectOrgId;
	}

	public Integer getClientOrgId() {
		return clientOrgId;
	}

	public void setClientOrgId(Integer clientOrgId) {
		this.clientOrgId = clientOrgId;
	}

	public Integer getClientParentOrgId() {
		return clientParentOrgId;
	}

	public void setClientParentOrgId(Integer clientParentOrgId) {
		this.clientParentOrgId = clientParentOrgId;
	}

	public Integer getClientParentId() {
		return clientParentId;
	}

	public void setClientParentId(Integer clientParentId) {
		this.clientParentId = clientParentId;
	}

	public Long getInvoiceNumber() {
		return invoiceNumber;
	}

	public void setInvoiceNumber(Long invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}

	public String getInvoiceDate() {
		return invoiceDate;
	}

	public void setInvoiceDate(String invoiceDate) {
		this.invoiceDate = invoiceDate;
	}

	public String getBatchHelper() {
		return batchHelper;
	}

	public void setBatchHelper(String batchHelper) {
		this.batchHelper = batchHelper;
	}

	public String getProjectNumber() {
		return projectNumber;
	}

	public void setProjectNumber(String projectNumber) {
		this.projectNumber = projectNumber;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getOfficeName() {
		return officeName;
	}

	public void setOfficeName(String officeName) {
		this.officeName = officeName;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public String getBatchEntryRpName() {
		return batchEntryRpName;
	}

	public void setBatchEntryRpName(String batchEntryRpName) {
		this.batchEntryRpName = batchEntryRpName;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}


}
