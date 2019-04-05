package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientContractDto implements Serializable {

	private static final long serialVersionUID = 4635382762991746156L;

	private Integer clientContractId;
	private Integer clientId;
	private Integer contractId;
	private int deleted;
	private int updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String contractName;
	private String contractType;
	private Integer copyToClientId;
	private boolean isCopyTargetOverwrite = false;
	private boolean isCopyTargetHasContracts = false;
	private String message = "";
	private String userId;
	private Integer contractTypeId;
	private Integer isNonAICP;

	public Integer getClientId() {
		return clientId;
	}

	public Integer getClientContractId() {
		return clientContractId;
	}

	public void setClientContractId(Integer clientContractId) {
		this.clientContractId = clientContractId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public int getDeleted() {
		return deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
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

	public Integer getCopyToClientId() {
		return copyToClientId;
	}

	public void setCopyToClientId(Integer copyToClientId) {
		this.copyToClientId = copyToClientId;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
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
