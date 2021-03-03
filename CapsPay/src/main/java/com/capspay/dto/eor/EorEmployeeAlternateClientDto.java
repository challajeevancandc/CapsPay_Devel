package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorEmployeeAlternateClientDto implements Serializable {

	private static final long serialVersionUID = -1905676448104509143L;

	private Integer eorEmployeeClientId;
	private Integer eorEmployeeId;
	private Integer clientId;
	private String ssn;
	private Integer clientEmployeeAlternateID;
	private Integer deleted;
	private Integer updateUser;
	private Date updateDatetime;
	private Integer createdBy;
	private Date createDatetime;

	public Integer getEorEmployeeClientId() {
		return eorEmployeeClientId;
	}

	public void setEorEmployeeClientId(Integer eorEmployeeClientId) {
		this.eorEmployeeClientId = eorEmployeeClientId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Integer getClientEmployeeAlternateID() {
		return clientEmployeeAlternateID;
	}

	public void setClientEmployeeAlternateID(Integer clientEmployeeAlternateID) {
		this.clientEmployeeAlternateID = clientEmployeeAlternateID;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

}