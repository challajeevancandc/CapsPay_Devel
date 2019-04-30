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
@Table(name = "Sick_Time_City_Zip_Code_Mapping")
public class SickTimeZipCodes implements Serializable  {
	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Sick_Time_City_Zip_Code_Mapping_Id")
	private Integer sickTimeZipCodeId;
	
	@Column(name="zip_from")
	private String zipCodeFrom;
	
	@Column(name="zip_to")
	private String zipCodeTo;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "effective_date")
	private String effectiveDate;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Sick_Rule_Id")
	private Integer sickTimeAccrualRuleId;
	
	@Column(name = "City")
	private String City;
	
	@Column(name = "County")
	private String County;
	
	@Column(name="State")
	private String State;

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

	public String getCity() {
		return City;
	}

	public void setCity(String city) {
		City = city;
	}

	public String getCounty() {
		return County;
	}

	public void setCounty(String county) {
		County = county;
	}

	public String getState() {
		return State;
	}

	public void setState(String state) {
		State = state;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

}
