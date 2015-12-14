package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientContractDto implements Serializable {

	private static final long serialVersionUID = 4635382762991746156L;

	private Long clientContractId;
	private Long clientId;
	private Long contractId;
	private int deleted = 0;
	private int updateCount = 0;
	private Date updateDatetime = new Date();
	private Long updateUser;
	private String contractName;
	private String contractType;
	private Long copyToClientId;
	private boolean isCopyTargetOverwrite = false;
	private boolean isCopyTargetHasContracts = false;
	private String message = "";
	private String userId;

	public Long getClientId() {
		return clientId;
	}

	public Long getClientContractId() {
		return clientContractId;
	}

	public void setClientContractId(Long clientContractId) {
		this.clientContractId = clientContractId;
	}

	public Long getContractId() {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public void setContractId(Long contractId) {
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

	public void setUpdateUser(Long updateUser) {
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

	public Long getCopyToClientId() {
		return copyToClientId;
	}

	public void setCopyToClientId(Long copyToClientId) {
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

}
