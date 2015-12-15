package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class NightPremiumDetailDto implements Serializable {

	private static final long serialVersionUID = -4175815896118505600L;

	private Integer nightPremiumDetailId;
	private Integer nightPremiumId;
	
	private String calledToWorkBegin; 
	private String calledToWorkEnd;
	
	private String workDayStartBegin;
	private String workDayStartEnd;
	private String premiumPercentage;
	
	private Integer payOn1xOnly;
	private Integer payAt1xOnly;
	private Integer payWorkedOnly;
	private Integer payOnGoldTime;
	
	private String maximumHourlyRate;
	
	private Integer includeTravelAM;
	private Integer includeTravelPM;
	private Integer includeMakeupAM;
	private Integer includeMakeupPM;
	
	private Date effectiveDate;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;

	public Integer getNightPremiumDetailId() {
		return nightPremiumDetailId;
	}

	public void setNightPremiumDetailId(Integer nightPremiumDetailId) {
		this.nightPremiumDetailId = nightPremiumDetailId;
	}

	public Integer getNightPremiumId() {
		return nightPremiumId;
	}

	public void setNightPremiumId(Integer nightPremiumId) {
		this.nightPremiumId = nightPremiumId;
	}

	public String getCalledToWorkBegin() {
		return calledToWorkBegin;
	}

	public void setCalledToWorkBegin(String calledToWorkBegin) {
		this.calledToWorkBegin = calledToWorkBegin;
	}

	public String getCalledToWorkEnd() {
		return calledToWorkEnd;
	}

	public void setCalledToWorkEnd(String calledToWorkEnd) {
		this.calledToWorkEnd = calledToWorkEnd;
	}

	public String getWorkDayStartBegin() {
		return workDayStartBegin;
	}

	public void setWorkDayStartBegin(String workDayStartBegin) {
		this.workDayStartBegin = workDayStartBegin;
	}

	public String getWorkDayStartEnd() {
		return workDayStartEnd;
	}

	public void setWorkDayStartEnd(String workDayStartEnd) {
		this.workDayStartEnd = workDayStartEnd;
	}

	public String getPremiumPercentage() {
		return premiumPercentage;
	}

	public void setPremiumPercentage(String premiumPercentage) {
		this.premiumPercentage = premiumPercentage;
	}

	public Integer getPayOn1xOnly() {
		return payOn1xOnly;
	}

	public void setPayOn1xOnly(Integer payOn1xOnly) {
		this.payOn1xOnly = payOn1xOnly;
	}

	public Integer getPayAt1xOnly() {
		return payAt1xOnly;
	}

	public void setPayAt1xOnly(Integer payAt1xOnly) {
		this.payAt1xOnly = payAt1xOnly;
	}

	public Integer getPayWorkedOnly() {
		return payWorkedOnly;
	}

	public void setPayWorkedOnly(Integer payWorkedOnly) {
		this.payWorkedOnly = payWorkedOnly;
	}

	public Integer getPayOnGoldTime() {
		return payOnGoldTime;
	}

	public void setPayOnGoldTime(Integer payOnGoldTime) {
		this.payOnGoldTime = payOnGoldTime;
	}
	
	public String getMaximumHourlyRate() {
		return maximumHourlyRate;
	}

	public void setMaximumHourlyRate(String maximumHourlyRate) {
		this.maximumHourlyRate = maximumHourlyRate;
	}

	public Integer getIncludeTravelAM() {
		return includeTravelAM;
	}

	public void setIncludeTravelAM(Integer includeTravelAM) {
		this.includeTravelAM = includeTravelAM;
	}

	public Integer getIncludeTravelPM() {
		return includeTravelPM;
	}

	public void setIncludeTravelPM(Integer includeTravelPM) {
		this.includeTravelPM = includeTravelPM;
	}

	public Integer getIncludeMakeupAM() {
		return includeMakeupAM;
	}

	public void setIncludeMakeupAM(Integer includeMakeupAM) {
		this.includeMakeupAM = includeMakeupAM;
	}

	public Integer getIncludeMakeupPM() {
		return includeMakeupPM;
	}

	public void setIncludeMakeupPM(Integer includeMakeupPM) {
		this.includeMakeupPM = includeMakeupPM;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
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

}
