package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Sick_Time_Zip_Code")
public class SickTimeZipCodes implements Serializable  {
	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Sick_Time_Zip_Code_Id")
	private Integer sickTimeZipCodeId;
	
	@Column(name="Zip_Code_From")
	private String zipCodeFrom;
	
	@Column(name="Zip_Code_To")
	private String zipCodeTo;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Sick_Rule_Id")
	private Integer sickTimeAccrualRuleId;

	public Integer getSickTimeZipCodeId() {
		return sickTimeZipCodeId;
	}

	public void setSickTimeZipCodeId(Integer sickTimeZipCodeId) {
		this.sickTimeZipCodeId = sickTimeZipCodeId;
	}

	public String getZipCodeFrom() {
		return zipCodeFrom;
	}

	public void setZipCodeFrom(String zipCodeFrom) {
		this.zipCodeFrom = zipCodeFrom;
	}

	public String getZipCodeTo() {
		return zipCodeTo;
	}

	public void setZipCodeTo(String zipCodeTo) {
		this.zipCodeTo = zipCodeTo;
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

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getSickTimeAccrualRuleId() {
		return sickTimeAccrualRuleId;
	}

	public void setSickTimeAccrualRuleId(Integer sickTimeAccrualRuleId) {
		this.sickTimeAccrualRuleId = sickTimeAccrualRuleId;
	}
	

}
