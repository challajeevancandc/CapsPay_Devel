package com.capspay.dto.eor;

public class UploadBatchFMSDto {
	
	private Integer batch;
	private String projectNum;
	private String projectName;
	private String customerNum;
	private String clientName;
	private Integer projectId;
	private Integer clientId;
	private Integer projectOrgId;
	private Integer clientOrgId;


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
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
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


}
