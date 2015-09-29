package com.capspay.dto.client;

import java.io.Serializable;
import java.math.BigInteger;
import java.util.Date;

public class ClientCoordinatorListDto implements Serializable {

	private static final long serialVersionUID = -1600544727012302730L;

	private BigInteger clientCoordinatorId;
	private BigInteger clientId;
	private String clientName;
	private BigInteger securityUserId;
	private String clientCoordinatorName;
	private Integer deleted = 0;
	private Date updateDatetime;
	private BigInteger updateUser;

	public BigInteger getClientCoordinatorId() {
		return clientCoordinatorId;
	}

	public void setClientCoordinatorId(BigInteger clientCoordinatorId) {
		this.clientCoordinatorId = clientCoordinatorId;
	}

	public BigInteger getClientId() {
		return clientId;
	}

	public void setClientId(BigInteger clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public BigInteger getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(BigInteger securityUserId) {
		this.securityUserId = securityUserId;
	}

	public String getClientCoordinatorName() {
		return clientCoordinatorName;
	}

	public void setClientCoordinatorName(String clientCoordinatorName) {
		this.clientCoordinatorName = clientCoordinatorName;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public BigInteger getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(BigInteger updateUser) {
		this.updateUser = updateUser;
	}

}
