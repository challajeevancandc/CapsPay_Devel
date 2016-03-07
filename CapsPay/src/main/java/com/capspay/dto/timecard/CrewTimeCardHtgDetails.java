package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class CrewTimeCardHtgDetails implements Serializable {

	private static final long serialVersionUID = -7238174137410862629L;

	// Contract
	private Integer timeRoundingMinutes;
	private Integer isGoldTimeSupported;

	// Schedule
	private Integer isExemptIndicator;
	private Integer isWeeklyOt; // Used for SAG

	// For On call contracts
	private Integer isOnCallIndicator;
	private Integer isOnCallPaySameAsNonExempt;
	private Integer isPayGoldOTOnly;
	private Integer isOnCallPayMp;
	private Integer isOnCallPayNp;
	private Integer isOnCallPayRv;
	private Integer isOnCallPayLd;
	private String sumToTotal;
	private Integer isScaleOtIndicator;
	private Integer isOnCallPayGoldOtOnly;

	private Integer isPayAtScaleRate;

	// Minimum Call Setup
	private BigDecimal minimumCallHours;

	// Contract - union - scale rate
	private BigDecimal scaleRate;

	// Minimum wages
	private BigDecimal minimumWage;

	// Previous Week details
	private BigDecimal previousWeekHours;

	// Batch Level settings
	private Integer isBatchWaiveMp;

	// From Current Time card
	private BigDecimal guaranteeHours;
	private BigDecimal previousDayTimeOut;
	private String rateUnit;
	private String timecardType;

	// For Day & Weekly calculation
	private BigDecimal totalHours;
	private BigDecimal workedHours;
	private BigDecimal totalWeeklyHours;
	private BigDecimal totalWeeklyWorkedHours;
	private BigDecimal totalMealHours;

	// Used for RV & NP calculation
	private BigDecimal workStartTime;
	private BigDecimal workEndTime;
	private BigDecimal hourlyBumpRate;
	private BigDecimal previousDayMultiplier;
	
	private int isCodChange;

	public Integer getTimeRoundingMinutes() {
		return timeRoundingMinutes;
	}

	public void setTimeRoundingMinutes(Integer timeRoundingMinutes) {
		this.timeRoundingMinutes = timeRoundingMinutes;
	}

	public Integer getIsExemptIndicator() {
		return isExemptIndicator;
	}

	public void setIsExemptIndicator(Integer isExemptIndicator) {
		this.isExemptIndicator = isExemptIndicator;
	}

	public Integer getIsWeeklyOt() {
		return isWeeklyOt;
	}

	public void setIsWeeklyOt(Integer isWeeklyOt) {
		this.isWeeklyOt = isWeeklyOt;
	}

	public Integer getIsOnCallIndicator() {
		return isOnCallIndicator;
	}

	public void setIsOnCallIndicator(Integer isOnCallIndicator) {
		this.isOnCallIndicator = isOnCallIndicator;
	}

	public Integer getIsOnCallPaySameAsNonExempt() {
		return isOnCallPaySameAsNonExempt;
	}

	public void setIsOnCallPaySameAsNonExempt(Integer isOnCallPaySameAsNonExempt) {
		this.isOnCallPaySameAsNonExempt = isOnCallPaySameAsNonExempt;
	}

	public Integer getIsPayGoldOTOnly() {
		return isPayGoldOTOnly;
	}

	public void setIsPayGoldOTOnly(Integer isPayGoldOTOnly) {
		this.isPayGoldOTOnly = isPayGoldOTOnly;
	}

	public Integer getIsOnCallPayMp() {
		return isOnCallPayMp;
	}

	public void setIsOnCallPayMp(Integer isOnCallPayMp) {
		this.isOnCallPayMp = isOnCallPayMp;
	}

	public Integer getIsOnCallPayNp() {
		return isOnCallPayNp;
	}

	public void setIsOnCallPayNp(Integer isOnCallPayNp) {
		this.isOnCallPayNp = isOnCallPayNp;
	}

	public Integer getIsOnCallPayRv() {
		return isOnCallPayRv;
	}

	public void setIsOnCallPayRv(Integer isOnCallPayRv) {
		this.isOnCallPayRv = isOnCallPayRv;
	}

	public Integer getIsOnCallPayLd() {
		return isOnCallPayLd;
	}

	public void setIsOnCallPayLd(Integer isOnCallPayLd) {
		this.isOnCallPayLd = isOnCallPayLd;
	}

	public String getSumToTotal() {
		return sumToTotal;
	}

	public void setSumToTotal(String sumToTotal) {
		this.sumToTotal = sumToTotal;
	}

	public Integer getIsScaleOtIndicator() {
		return isScaleOtIndicator;
	}

	public void setIsScaleOtIndicator(Integer isScaleOtIndicator) {
		this.isScaleOtIndicator = isScaleOtIndicator;
	}

	public Integer getIsOnCallPayGoldOtOnly() {
		return isOnCallPayGoldOtOnly;
	}

	public void setIsOnCallPayGoldOtOnly(Integer isOnCallPayGoldOtOnly) {
		this.isOnCallPayGoldOtOnly = isOnCallPayGoldOtOnly;
	}

	public Integer getIsPayAtScaleRate() {
		return isPayAtScaleRate;
	}

	public void setIsPayAtScaleRate(Integer isPayAtScaleRate) {
		this.isPayAtScaleRate = isPayAtScaleRate;
	}

	public BigDecimal getMinimumCallHours() {
		return minimumCallHours;
	}

	public void setMinimumCallHours(BigDecimal minimumCallHours) {
		this.minimumCallHours = minimumCallHours;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public BigDecimal getMinimumWage() {
		return minimumWage;
	}

	public void setMinimumWage(BigDecimal minimumWage) {
		this.minimumWage = minimumWage;
	}

	public BigDecimal getPreviousWeekHours() {
		return previousWeekHours;
	}

	public void setPreviousWeekHours(BigDecimal previousWeekHours) {
		this.previousWeekHours = previousWeekHours;
	}

	public Integer getIsBatchWaiveMp() {
		return isBatchWaiveMp;
	}

	public void setIsBatchWaiveMp(Integer isBatchWaiveMp) {
		this.isBatchWaiveMp = isBatchWaiveMp;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public BigDecimal getPreviousDayTimeOut() {
		return previousDayTimeOut;
	}

	public void setPreviousDayTimeOut(BigDecimal previousDayTimeOut) {
		this.previousDayTimeOut = previousDayTimeOut;
	}

	public String getRateUnit() {
		return rateUnit;
	}

	public void setRateUnit(String rateUnit) {
		this.rateUnit = rateUnit;
	}

	public String getTimecardType() {
		return timecardType;
	}

	public void setTimecardType(String timecardType) {
		this.timecardType = timecardType;
	}

	public BigDecimal getTotalHours() {
		return totalHours;
	}

	public void setTotalHours(BigDecimal totalHours) {
		this.totalHours = totalHours;
	}

	public BigDecimal getWorkedHours() {
		return workedHours;
	}

	public void setWorkedHours(BigDecimal workedHours) {
		this.workedHours = workedHours;
	}

	public BigDecimal getTotalWeeklyHours() {
		return totalWeeklyHours;
	}

	public void setTotalWeeklyHours(BigDecimal totalWeeklyHours) {
		this.totalWeeklyHours = totalWeeklyHours;
	}

	public BigDecimal getTotalMealHours() {
		return totalMealHours;
	}

	public void setTotalMealHours(BigDecimal totalMealHours) {
		this.totalMealHours = totalMealHours;
	}

	public BigDecimal getWorkStartTime() {
		return workStartTime;
	}

	public void setWorkStartTime(BigDecimal workStartTime) {
		this.workStartTime = workStartTime;
	}

	public BigDecimal getWorkEndTime() {
		return workEndTime;
	}

	public void setWorkEndTime(BigDecimal workEndTime) {
		this.workEndTime = workEndTime;
	}

	public BigDecimal getHourlyBumpRate() {
		return hourlyBumpRate;
	}

	public void setHourlyBumpRate(BigDecimal hourlyBumpRate) {
		this.hourlyBumpRate = hourlyBumpRate;
	}

	public Integer getIsGoldTimeSupported() {
		return isGoldTimeSupported;
	}

	public void setIsGoldTimeSupported(Integer isGoldTimeSupported) {
		this.isGoldTimeSupported = isGoldTimeSupported;
	}

	public BigDecimal getTotalWeeklyWorkedHours() {
		return totalWeeklyWorkedHours;
	}

	public void setTotalWeeklyWorkedHours(BigDecimal totalWeeklyWorkedHours) {
		this.totalWeeklyWorkedHours = totalWeeklyWorkedHours;
	}

	public int getIsCodChange() {
		return isCodChange;
	}

	public void setIsCodChange(int isCodChange) {
		this.isCodChange = isCodChange;
	}

	public BigDecimal getPreviousDayMultiplier() {
		return previousDayMultiplier;
	}

	public void setPreviousDayMultiplier(BigDecimal previousDayMultiplier) {
		this.previousDayMultiplier = previousDayMultiplier;
	}

}
