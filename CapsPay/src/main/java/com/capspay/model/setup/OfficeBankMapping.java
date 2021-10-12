package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Office_Bank_Mapping")
public class OfficeBankMapping implements Serializable {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Office_Bank_Mapping_Id")
	private Integer officeBankMappingId; 
	
	@Column(name = "Office_Id")
	private Integer officeId;	
	
	@Column(name = "Bank_Id")
	private Integer bankId;
	
	@Column(name = "Eor_Id")
	private Integer eorId;
	
	@Column(name = "Is_Deleted")
	private Integer isDeleted;
	
	@Column(name = "Created_On")
	private Date createdOn;
	
	@Column(name = "Created_By")
	private Integer createdBy;
	
	@Column(name = "Updated_On")
	private Date updatedOn;
	
	@Column(name = "Updated_By")
	private int updatedBy;
	
	@Column(name = "Update_Count")
	private int updateCount;
	
	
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

	public Integer getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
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

	public int getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(int updatedBy) {
		this.updatedBy = updatedBy;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}
	
	
	
}
