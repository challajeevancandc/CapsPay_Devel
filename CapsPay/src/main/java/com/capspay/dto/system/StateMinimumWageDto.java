package com.capspay.dto.system;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * Dto for client - State Minimum Wages
 * 
 * @author pdevi
 * 
 */
public class StateMinimumWageDto implements Serializable {

	private static final long serialVersionUID = 2944619201974196739L;

	private Integer stateMinimumWageId;
	private String stateCode;
	private Integer locationId;
	private String effectiveDate;
	private BigDecimal minimumWage;
	private String locationCode;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private BigDecimal dailyMinWageExempt;
	private BigDecimal weeklyMinWageExempt;

	public Integer getStateMinimumWageId() {
		return stateMinimumWageId;
	}

	public void setStateMinimumWageId(Integer stateMinimumWageId) {
		this.stateMinimumWageId = stateMinimumWageId;
	}

	public String getStateCode() {
		return stateCode;
	}

	public void setStateCode(String stateCode) {
		this.stateCode = stateCode;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getMinimumWage() {
		return minimumWage;
	}

	public void setMinimumWage(BigDecimal minimumWage) {
		this.minimumWage = minimumWage;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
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

	public BigDecimal getDailyMinWageExempt() {
		return dailyMinWageExempt;
	}

	public void setDailyMinWageExempt(BigDecimal dailyMinWageExempt) {
		this.dailyMinWageExempt = dailyMinWageExempt;
	}

	public BigDecimal getWeeklyMinWageExempt() {
		return weeklyMinWageExempt;
	}

	public void setWeeklyMinWageExempt(BigDecimal weeklyMinWageExempt) {
		this.weeklyMinWageExempt = weeklyMinWageExempt;
	}
}
