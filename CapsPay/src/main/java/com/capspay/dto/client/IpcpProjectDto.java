package com.capspay.dto.client;

import java.util.Date;

public class IpcpProjectDto {
	
	private Integer projectNumber;
    private String projectName;
    private Integer clientNumber;
    private String clientName;
    private String creationDate;
    private boolean isMinDataEntryReq;
    private Integer projectAssessmentType;
    private Integer id;

    
    private Integer clientGroup;
    private String clientGroupName;
    private Integer producerNumber;
    private String producerName;
    private Integer prodCoNumber;
    private String prodCoName;
    private String dbCode;
    
    public IpcpProjectDto() {}

	public Integer getProjectNumber() {
		return projectNumber;
	}

	public void setProjectNumber(Integer projectNumber) {
		this.projectNumber = projectNumber;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Integer getClientGroup() {
		return clientGroup;
	}

	public void setClientGroup(Integer clientGroup) {
		this.clientGroup = clientGroup;
	}

	public String getClientGroupName() {
		return clientGroupName;
	}

	public void setClientGroupName(String clientGroupName) {
		this.clientGroupName = clientGroupName;
	}

	public Integer getClientNumber() {
		return clientNumber;
	}

	public void setClientNumber(Integer clientNumber) {
		this.clientNumber = clientNumber;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public Integer getProducerNumber() {
		return producerNumber;
	}

	public void setProducerNumber(Integer producerNumber) {
		this.producerNumber = producerNumber;
	}

	public String getProducerName() {
		return producerName;
	}

	public void setProducerName(String producerName) {
		this.producerName = producerName;
	}

	public Integer getProdCoNumber() {
		return prodCoNumber;
	}

	public void setProdCoNumber(Integer prodCoNumber) {
		this.prodCoNumber = prodCoNumber;
	}

	public String getProdCoName() {
		return prodCoName;
	}

	public void setProdCoName(String prodCoName) {
		this.prodCoName = prodCoName;
	}

	public String getCreationDate() {
		return creationDate;
	}

	public void setCreationDate(String creationDate) {
		this.creationDate = creationDate;
	}

	public boolean isMinDataEntryReq() {
		return isMinDataEntryReq;
	}

	public void setMinDataEntryReq(boolean isMinDataEntryReq) {
		this.isMinDataEntryReq = isMinDataEntryReq;
	}

	public String getDbCode() {
		return dbCode;
	}

	public void setDbCode(String dbCode) {
		this.dbCode = dbCode;
	}

	public Integer getProjectAssessmentType() {
		return projectAssessmentType;
	}

	public void setProjectAssessmentType(Integer projectAssessmentType) {
		this.projectAssessmentType = projectAssessmentType;
	}

	public Integer getId() {
		return id;
	}

	public void setId(Integer id) {
		this.id = id;
	}
    
    
}
