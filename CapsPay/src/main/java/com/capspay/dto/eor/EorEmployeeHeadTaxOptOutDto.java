package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorEmployeeHeadTaxOptOutDto implements Serializable {

	private static final long serialVersionUID = 3295062806116300384L;

	private Integer eorEmployeeHeadTaxOptOutId;
	private Integer eorEmployeeId;
	private Integer nonSymmetryTaxId;
	private String taxTypeDescription;
	private String effectiveDate;
	private String notes;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private Integer inActive;


	public Integer getEorEmployeeHeadTaxOptOutId() {
		return eorEmployeeHeadTaxOptOutId;
	}

	public void setEorEmployeeHeadTaxOptOutId(Integer eorEmployeeHeadTaxOptOutId) {
		this.eorEmployeeHeadTaxOptOutId = eorEmployeeHeadTaxOptOutId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Integer nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public String getTaxTypeDescription() {
		return taxTypeDescription;
	}

	public void setTaxTypeDescription(String taxTypeDescription) {
		this.taxTypeDescription = taxTypeDescription;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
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

	public Integer getInActive() {
		return inActive;
	}

	public void setInActive(Integer inActive) {
		this.inActive = inActive;
	}

}