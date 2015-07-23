package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class NightPremiumDetailDto implements Serializable {

	private static final long serialVersionUID = -4175815896118505600L;

	private Long id;
	private Long idnightPremium;
	private Double calledToWorkBegin;
	private Double calledToWorkEnd;
	private Double workDayStartBegin;
	private Double workDayStartEnd;
	private Double premiumPercentage;
	private Integer payOn1xOnly;
	private Integer payAt1xOnly;
	private Integer payWorkedOnly;
	private Integer payOnGoldTime;
	private Integer maxHourlyRate;
	private Integer inclTravelAM;
	private Integer inclTravelPM;
	private Integer inclMkupAM;
	private Integer inclMkupPM;
	private Date effectiveDate;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private Boolean success = false;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public Long getIdnightPremium() {
		return idnightPremium;
	}

	public void setIdnightPremium(Long idnightPremium) {
		this.idnightPremium = idnightPremium;
	}

	public Double getCalledToWorkBegin() {
		return calledToWorkBegin;
	}

	public void setCalledToWorkBegin(Double calledToWorkBegin) {
		this.calledToWorkBegin = calledToWorkBegin;
	}

	public Double getCalledToWorkEnd() {
		return calledToWorkEnd;
	}

	public void setCalledToWorkEnd(Double calledToWorkEnd) {
		this.calledToWorkEnd = calledToWorkEnd;
	}

	public Double getWorkDayStartBegin() {
		return workDayStartBegin;
	}

	public void setWorkDayStartBegin(Double workDayStartBegin) {
		this.workDayStartBegin = workDayStartBegin;
	}

	public Double getWorkDayStartEnd() {
		return workDayStartEnd;
	}

	public void setWorkDayStartEnd(Double workDayStartEnd) {
		this.workDayStartEnd = workDayStartEnd;
	}

	public Double getPremiumPercentage() {
		return premiumPercentage;
	}

	public void setPremiumPercentage(Double premiumPercentage) {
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

	public Integer getMaxHourlyRate() {
		return maxHourlyRate;
	}

	public void setMaxHourlyRate(Integer maxHourlyRate) {
		this.maxHourlyRate = maxHourlyRate;
	}

	public Integer getInclTravelAM() {
		return inclTravelAM;
	}

	public void setInclTravelAM(Integer inclTravelAM) {
		this.inclTravelAM = inclTravelAM;
	}

	public Integer getInclTravelPM() {
		return inclTravelPM;
	}

	public void setInclTravelPM(Integer inclTravelPM) {
		this.inclTravelPM = inclTravelPM;
	}

	public Integer getInclMkupAM() {
		return inclMkupAM;
	}

	public void setInclMkupAM(Integer inclMkupAM) {
		this.inclMkupAM = inclMkupAM;
	}

	public Integer getInclMkupPM() {
		return inclMkupPM;
	}

	public void setInclMkupPM(Integer inclMkupPM) {
		this.inclMkupPM = inclMkupPM;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
