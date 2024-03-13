package com.capspay.dto.eor;

public class OriginalCheckFMSDto {
	private Long invoiceGroupId;
	private Integer eorId;
	private String payDate;
	private Integer clientId;
	private Integer projectId;
	private Integer updatedBy;
	private String clientName;
	private String customerNum;
	private String projectName;
	private Integer projectOrgId;	
	private Integer clientOrgId;
	private Integer parentClientId;	
	private Integer parentClientOrgId;	
	private String parentClientName;	
	
	
	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public Integer getEorId() {
		return eorId;
	}
	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	public String getPayDate() {
		return payDate;
	}
	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	public Integer getUpdatedBy() {
		return updatedBy;
	}
	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}
	public String getClientName() {
		return clientName;
	}
	public void setClientName(String clientName) {
		this.clientName = clientName;
	}
	public String getCustomerNum() {
		return customerNum;
	}
	public void setCustomerNum(String customerNum) {
		this.customerNum = customerNum;
	}
	public String getProjectName() {
		return projectName;
	}
	public void setProjectName(String projectName) {
		this.projectName = projectName;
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
	public Integer getParentClientId() {
		return parentClientId;
	}
	public void setParentClientId(Integer parentClientId) {
		this.parentClientId = parentClientId;
	}
	public Integer getParentClientOrgId() {
		return parentClientOrgId;
	}
	public void setParentClientOrgId(Integer parentClientOrgId) {
		this.parentClientOrgId = parentClientOrgId;
	}
	public String getParentClientName() {
		return parentClientName;
	}
	public void setParentClientName(String parentClientName) {
		this.parentClientName = parentClientName;
	}

}
