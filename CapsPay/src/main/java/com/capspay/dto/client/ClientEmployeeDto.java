package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientEmployeeDto implements Serializable {

	private static final long serialVersionUID = -743099722557039445L;

	private Integer clientEmployeeId;
	private Integer clientId;
	private String lastName;
	private String firstName;
	private String sscn;
	private String workersCompTypeCode;
	private String amEmployeeNumber;
	private String email;
	private String sutaState;
	private Integer isCorpInd;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private Integer eorEmployeeId;
	private String userId;
	private int eorId = 0;
	private Integer projectEmployeeId;
	private String message;

	private String maskedSsn;

	private String maskedAmEmployeeNumber;
	

	public Integer getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Integer clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getSscn() {
		return sscn;
	}

	public void setSscn(String ssn) {
		this.sscn = ssn;
	}

	public String getWorkersCompTypeCode() {
		return workersCompTypeCode;
	}

	public void setWorkersCompTypeCode(String workersCompTypeCode) {
		this.workersCompTypeCode = workersCompTypeCode;
	}

	public String getAmEmployeeNumber() {
		return amEmployeeNumber;
	}

	public void setAmEmployeeNumber(String amEmployeeNumber) {
		this.amEmployeeNumber = amEmployeeNumber;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getSutaState() {
		return sutaState;
	}

	public void setSutaState(String sutaState) {
		this.sutaState = sutaState;
	}

	public Integer getIsCorpInd() {
		return isCorpInd;
	}

	public void setIsCorpInd(Integer isCorpInd) {
		this.isCorpInd = isCorpInd;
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

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public int getEorId() {
		return eorId;
	}

	public void setEorId(int eorId) {
		this.eorId = eorId;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getMaskedSsn() {
		return maskedSsn;
	}

	public void setMaskedSsn(String maskedSsn) {
		this.maskedSsn = maskedSsn;
	}

	public String getMaskedAmEmployeeNumber() {
		return maskedAmEmployeeNumber;
	}

	public void setMaskedAmEmployeeNumber(String maskedAmEmployeeNumber) {
		this.maskedAmEmployeeNumber = maskedAmEmployeeNumber;
	}
}
