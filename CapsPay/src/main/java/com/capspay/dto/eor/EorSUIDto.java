package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorSUIDto implements Serializable {

	private static final long serialVersionUID = -7209188524098139600L;

	private Integer eorSuiId;
	private Integer eorId;
	private String state;
	private Integer year;
	private Double rate;
	private Integer includeOtherStateSuiWagesInYtd;
	private String effectiveDate;
	private Date importDatetime;
	private String importFileName;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
	private Boolean success = false;

	public Integer getEorSuiId() {
		return eorSuiId;
	}

	public void setEorSuiId(Integer eorSuiId) {
		this.eorSuiId = eorSuiId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public Integer getYear() {
		return year;
	}

	public void setYear(Integer year) {
		this.year = year;
	}

	public Double getRate() {
		return rate;
	}

	public void setRate(Double rate) {
		this.rate = rate;
	}

	public Integer getIncludeOtherStateSuiWagesInYtd() {
		return includeOtherStateSuiWagesInYtd;
	}

	public void setIncludeOtherStateSuiWagesInYtd(
			Integer includeOtherStateSuiWagesInYtd) {
		this.includeOtherStateSuiWagesInYtd = includeOtherStateSuiWagesInYtd;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Date getImportDatetime() {
		return importDatetime;
	}

	public void setImportDatetime(Date importDatetime) {
		this.importDatetime = importDatetime;
	}

	public String getImportFileName() {
		return importFileName;
	}

	public void setImportFileName(String importFileName) {
		this.importFileName = importFileName;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
