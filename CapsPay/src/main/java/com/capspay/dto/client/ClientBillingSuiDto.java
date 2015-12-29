package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

/**
 * @author apuppala
 */
public class ClientBillingSuiDto implements Serializable {

	private static final long serialVersionUID = -5631007741856328307L;

	private Integer clientId;
	private Integer clientBillingSuiId;
	private Integer eorId;
	private String state;
	private Double rate;
	private Integer year;
	private String effectiveDate;
	private Date updateDatetime;
	private Integer isIncludeOtherStateSuiWagesInYtd;
	private Date importDateTime;
	private String importFileName;
	private Integer deleted;
	private Integer updateCount;
	private Integer updateUser;
	private Date createDatetime;
	private String userId;

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getClientBillingSuiId() {
		return clientBillingSuiId;
	}

	public void setClientBillingSuiId(Integer clientBillingSuiId) {
		this.clientBillingSuiId = clientBillingSuiId;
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

	public Double getRate() {
		return rate;
	}

	public void setRate(Double rate) {
		this.rate = rate;
	}

	public Integer getYear() {
		return year;
	}

	public void setYear(Integer year) {
		this.year = year;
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

	public Integer getIsIncludeOtherStateSuiWagesInYtd() {
		return isIncludeOtherStateSuiWagesInYtd;
	}

	public void setIsIncludeOtherStateSuiWagesInYtd(
			Integer isIncludeOtherStateSuiWagesInYtd) {
		this.isIncludeOtherStateSuiWagesInYtd = isIncludeOtherStateSuiWagesInYtd;
	}

	public Date getImportDateTime() {
		return importDateTime;
	}

	public void setImportDateTime(Date importDateTime) {
		this.importDateTime = importDateTime;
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

}
