package com.capspay.dto.projects;

import java.io.Serializable;
import java.util.Date;

public class ProjectContractDto implements Serializable {

	private static final long serialVersionUID = 6723332662189846296L;

	private Integer projectContractId;
	private Integer projectId;
	private Integer contractId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String contractName;
	private String contractType;
	private Integer contractTypeId;
	
	private Integer copyToProjectId;
	private boolean isCopyTargetOverwrite;
	private boolean isCopyTargetHasContracts;
	private String message;
	private Integer isNonAICP;

	public Integer getProjectContractId() {
		return projectContractId;
	}

	public void setProjectContractId(Integer projectContractId) {
		this.projectContractId = projectContractId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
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

	public Integer getCopyToProjectId() {
		return copyToProjectId;
	}

	public void setCopyToProjectId(Integer copyToProjectId) {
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

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public Integer getIsNonAICP() {
		return isNonAICP;
	}

	public void setIsNonAICP(Integer isNonAICP) {
		this.isNonAICP = isNonAICP;
	}

}
