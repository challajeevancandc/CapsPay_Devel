package com.capspay.dto.projects;

import java.io.Serializable;
import java.util.Date;

public class ProjectContractDto implements Serializable {

	private static final long serialVersionUID = 6723332662189846296L;

	private Long projectContractId;
	private Long projectId;
	private Long contractId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;
	private String userId;
	private String contractName;
	private String contractType;
	
	private Long copyToProjectId;
	private boolean isCopyTargetOverwrite;
	private boolean isCopyTargetHasContracts;
	private String message;

	public Long getProjectContractId() {
		return projectContractId;
	}

	public void setProjectContractId(Long projectContractId) {
		this.projectContractId = projectContractId;
	}

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public Long getCopyToProjectId() {
		return copyToProjectId;
	}

	public void setCopyToProjectId(Long copyToProjectId) {
		this.copyToProjectId = copyToProjectId;
	}

	public boolean isCopyTargetOverwrite() {
		return isCopyTargetOverwrite;
	}

	public void setCopyTargetOverwrite(boolean isCopyTargetOverwrite) {
		this.isCopyTargetOverwrite = isCopyTargetOverwrite;
	}

	public boolean isCopyTargetHasContracts() {
		return isCopyTargetHasContracts;
	}

	public void setCopyTargetHasContracts(boolean isCopyTargetHasContracts) {
		this.isCopyTargetHasContracts = isCopyTargetHasContracts;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

}
