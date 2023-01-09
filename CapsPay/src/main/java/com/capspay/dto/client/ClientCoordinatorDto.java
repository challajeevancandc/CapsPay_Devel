package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientCoordinatorDto implements Serializable {

	private static final long serialVersionUID = -1600544727012302730L;

	private Integer clientCoordinatorId;
	private Integer clientId;
	private String clientName;
	private Integer securityUserId;
	private String clientCoordinatorName;
	private Integer deleted = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String message = "";
	private Integer updateCount = 0;
	private String coordinatorType;
	private String coordinatorOffice;
	private Integer officeId;
	private String email;
	private Integer isAddCoordToStudioPlus;

	public Integer getClientCoordinatorId() {
		return clientCoordinatorId;
	}

	public void setClientCoordinatorId(Integer clientCoordinatorId) {
		this.clientCoordinatorId = clientCoordinatorId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public Integer getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Integer securityUserId) {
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

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public String getCoordinatorType() {
		return coordinatorType;
	}

	public void setCoordinatorType(String coordinatorType) {
		this.coordinatorType = coordinatorType;
	}

	public String getCoordinatorOffice() {
		return coordinatorOffice;
	}

	public void setCoordinatorOffice(String coordinatorOffice) {
		this.coordinatorOffice = coordinatorOffice;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public Integer getIsAddCoordToStudioPlus() {
		return isAddCoordToStudioPlus;
	}

	public void setIsAddCoordToStudioPlus(Integer isAddCoordToStudioPlus) {
		this.isAddCoordToStudioPlus = isAddCoordToStudioPlus;
	}	
}