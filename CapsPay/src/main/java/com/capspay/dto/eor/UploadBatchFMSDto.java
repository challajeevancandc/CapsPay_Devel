package com.capspay.dto.eor;

public class UploadBatchFMSDto {
	
	private Integer batch;
	private String projectNum;
	private String projectName;
	private String customerNum;
	private String clientName;
	private Long projectId;
	private Long clientId;
	private String projectOrgId;


	
	
	public String getProjectNum() {
		return projectNum;
	}
	public void setProjectNum(String projectNum) {
		this.projectNum = projectNum;
	}
	public String getProjectName() {
		return projectName;
	}
	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}
	public String getClientName() {
		return clientName;
	}
	public void setClientName(String clientName) {
		this.clientName = clientName;
	}
	public Long getProjectId() {
		return projectId;
	}
	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}
	public Long getClientId() {
		return clientId;
	}
	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}
	public String getCustomerNum() {
		return customerNum;
	}
	public void setCustomerNum(String customerNum) {
		this.customerNum = customerNum;
	}
	public Integer getBatch() {
		return batch;
	}
	public void setBatch(Integer batch) {
		this.batch = batch;
	}
	public String getProjectOrgId() {
		return projectOrgId;
	}
	public void setProjectOrgId(String projectOrgId) {
		this.projectOrgId = projectOrgId;
	}


}
