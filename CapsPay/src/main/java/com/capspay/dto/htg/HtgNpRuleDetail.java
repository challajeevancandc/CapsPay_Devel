package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgNpRuleDetail implements Serializable {

	private static final long serialVersionUID = 8753186055062617757L;

	private Integer nightPremiumDetailId;
	private Integer nightPremiumId;
	private String description;

	private BigDecimal calledToWorkBegin;
	private BigDecimal calledToWorkEnd;
	private BigDecimal workDayStartBegin;
	private BigDecimal workDayStartEnd;
	private BigDecimal premiumPercentage;
	private BigDecimal maximumHourlyRate;

	private Integer isPayOn1xOnly;
	private Integer isPayAt1xOnly;
	private Integer isPayWorkedOnly;
	private Integer isPayOnGoldTime;

	private Integer isIncludeTravelAM;
	private Integer isIncludeTravelPM;
	private Integer isIncludeMakeupAM;
	private Integer isIncludeMakeupPM;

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

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public BigDecimal getCalledToWorkBegin() {
		return calledToWorkBegin;
	}

	public void setCalledToWorkBegin(BigDecimal calledToWorkBegin) {
		this.calledToWorkBegin = calledToWorkBegin;
	}

	public BigDecimal getCalledToWorkEnd() {
		return calledToWorkEnd;
	}

	public void setCalledToWorkEnd(BigDecimal calledToWorkEnd) {
		this.calledToWorkEnd = calledToWorkEnd;
	}

	public BigDecimal getWorkDayStartBegin() {
		return workDayStartBegin;
	}

	public void setWorkDayStartBegin(BigDecimal workDayStartBegin) {
		this.workDayStartBegin = workDayStartBegin;
	}

	public BigDecimal getWorkDayStartEnd() {
		return workDayStartEnd;
	}

	public void setWorkDayStartEnd(BigDecimal workDayStartEnd) {
		this.workDayStartEnd = workDayStartEnd;
	}

	public BigDecimal getPremiumPercentage() {
		return premiumPercentage;
	}

	public void setPremiumPercentage(BigDecimal premiumPercentage) {
		this.premiumPercentage = premiumPercentage;
	}

	public BigDecimal getMaximumHourlyRate() {
		return maximumHourlyRate;
	}

	public void setMaximumHourlyRate(BigDecimal maximumHourlyRate) {
		this.maximumHourlyRate = maximumHourlyRate;
	}

	public Integer getIsPayOn1xOnly() {
		return isPayOn1xOnly;
	}

	public void setIsPayOn1xOnly(Integer isPayOn1xOnly) {
		this.isPayOn1xOnly = isPayOn1xOnly;
	}

	public Integer getIsPayAt1xOnly() {
		return isPayAt1xOnly;
	}

	public void setIsPayAt1xOnly(Integer isPayAt1xOnly) {
		this.isPayAt1xOnly = isPayAt1xOnly;
	}

	public Integer getIsPayWorkedOnly() {
		return isPayWorkedOnly;
	}

	public void setIsPayWorkedOnly(Integer isPayWorkedOnly) {
		this.isPayWorkedOnly = isPayWorkedOnly;
	}

	public Integer getIsPayOnGoldTime() {
		return isPayOnGoldTime;
	}

	public void setIsPayOnGoldTime(Integer isPayOnGoldTime) {
		this.isPayOnGoldTime = isPayOnGoldTime;
	}

	public Integer getIsIncludeTravelAM() {
		return isIncludeTravelAM;
	}

	public void setIsIncludeTravelAM(Integer isIncludeTravelAM) {
		this.isIncludeTravelAM = isIncludeTravelAM;
	}

	public Integer getIsIncludeTravelPM() {
		return isIncludeTravelPM;
	}

	public void setIsIncludeTravelPM(Integer isIncludeTravelPM) {
		this.isIncludeTravelPM = isIncludeTravelPM;
	}

	public Integer getIsIncludeMakeupAM() {
		return isIncludeMakeupAM;
	}

	public void setIsIncludeMakeupAM(Integer isIncludeMakeupAM) {
		this.isIncludeMakeupAM = isIncludeMakeupAM;
	}

	public Integer getIsIncludeMakeupPM() {
		return isIncludeMakeupPM;
	}

	public void setIsIncludeMakeupPM(Integer isIncludeMakeupPM) {
		this.isIncludeMakeupPM = isIncludeMakeupPM;
	}

}
