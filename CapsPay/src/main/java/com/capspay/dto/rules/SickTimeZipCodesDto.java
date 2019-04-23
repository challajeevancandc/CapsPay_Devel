package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class SickTimeZipCodesDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer sickTimeZipCodeId;
	private String zipCodeFrom;
	private String zipCodeTo;
	private String effectiveDate;
	private Date updateDatetime;
	private Integer updateCount;
	private String userId;
	private Integer deleted;
	private Integer updateUser;
	private Integer sickTimeAccrualRuleId;
	private String sickRuleName;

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

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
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

	public Integer getSickTimeAccrualRuleId() {
		return sickTimeAccrualRuleId;
	}

	public void setSickTimeAccrualRuleId(Integer sickTimeAccrualRuleId) {
		this.sickTimeAccrualRuleId = sickTimeAccrualRuleId;
	}

	public String getSickRuleName() {
		return sickRuleName;
	}

	public void setSickRuleName(String sickRuleName) {
		this.sickRuleName = sickRuleName;
	}

}
