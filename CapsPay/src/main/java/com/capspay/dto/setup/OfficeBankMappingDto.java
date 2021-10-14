package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class OfficeBankMappingDto implements Serializable{
	
	private Integer officeBankMappingId; 
	private Integer officeId;
	private Integer bankId;
	private Integer eorId;
	private Integer deleted = 0;
	private Date createdOn;
	private Integer createdBy;
	private Date updatedOn = new Date();
	private int updateUser;
	private int updateCount;
	
	private Boolean success = false;
	
	
	public Integer getOfficeBankMappingId() {
		return officeBankMappingId;
	}

	public void setOfficeBankMappingId(Integer officeBankMappingId) {
		this.officeBankMappingId = officeBankMappingId;
	}

	public Integer getOfficeId() {
		return officeId;
	}
	
	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}
	
	public Integer getBankId() {
		return bankId;
	}
	
	public void setBankId(Integer bankId) {
		this.bankId = bankId;
	}
	
	public Integer getEorId() {
		return eorId;
	}
	
	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
		
	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Date getCreatedOn() {
		return createdOn;
	}
	
	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}
	
	public Integer getCreatedBy() {
		return createdBy;
	}
	
	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}
	
	public Date getUpdatedOn() {
		return updatedOn;
	}
	
	public void setUpdatedOn(Date updatedOn) {
		this.updatedOn = updatedOn;
	}
	
	public Boolean getSuccess() {
		return success;
	}
	
	public void setSuccess(Boolean success) {
		this.success = success;
	}

	public int getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(int updateUser) {
		this.updateUser = updateUser;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}
	
	
}
