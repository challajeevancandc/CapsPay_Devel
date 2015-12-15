package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;

public class ConsecDayRulesDetailDto implements Serializable {
	
	private static final long serialVersionUID = 1L;
	
	private Integer consecutiveDayRuleDetailId;
	private Integer consecutiveDayRuleId;
	private Integer dayType;
	private String effectiveDate;
	private Integer countsToConsec;
	private Integer countsToWorkweek;
	private Integer countsTo2ConsecIdle;
	private Integer includeInWklyOtTotal;
	private Integer includeDayInWklyGuar;
	private Integer consecutiveDayPayBandId;
	private String payCode;
	private String payRateSrc;
	private BigDecimal payHours;
	private BigDecimal otPremium ;
	private String pensionCode;
	private BigDecimal pensionHours;
	private Integer deleted = 0;
	private Integer oneIdleBreaksWeek;
	
	
	public Integer getConsecutiveDayRuleDetailId() {
		return consecutiveDayRuleDetailId;
	}

	public void setConsecutiveDayRuleDetailId(Integer consecutiveDayRuleDetailId) {
		this.consecutiveDayRuleDetailId = consecutiveDayRuleDetailId;
	}

	public Integer getConsecutiveDayRuleId() {
		return consecutiveDayRuleId;
	}

	public void setConsecutiveDayRuleId(Integer consecutiveDayRuleId) {
		this.consecutiveDayRuleId = consecutiveDayRuleId;
	}

	public Integer getDayType() {
		return dayType;
	}

	public void setDayType(Integer dayType) {
		this.dayType = dayType;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Integer getCountsToConsec() {
		return countsToConsec;
	}

	public void setCountsToConsec(Integer countsToConsec) {
		this.countsToConsec = countsToConsec;
	}

	public Integer getCountsToWorkweek() {
		return countsToWorkweek;
	}

	public void setCountsToWorkweek(Integer countsToWorkweek) {
		this.countsToWorkweek = countsToWorkweek;
	}

	public Integer getCountsTo2ConsecIdle() {
		return countsTo2ConsecIdle;
	}

	public void setCountsTo2ConsecIdle(Integer countsTo2ConsecIdle) {
		this.countsTo2ConsecIdle = countsTo2ConsecIdle;
	}

	public Integer getIncludeInWklyOtTotal() {
		return includeInWklyOtTotal;
	}

	public void setIncludeInWklyOtTotal(Integer includeInWklyOtTotal) {
		this.includeInWklyOtTotal = includeInWklyOtTotal;
	}

	public Integer getIncludeDayInWklyGuar() {
		return includeDayInWklyGuar;
	}

	public void setIncludeDayInWklyGuar(Integer includeDayInWklyGuar) {
		this.includeDayInWklyGuar = includeDayInWklyGuar;
	}

	public Integer getConsecutiveDayPayBandId() {
		return consecutiveDayPayBandId;
	}

	public void setConsecutiveDayPayBandId(Integer consecutiveDayPayBandId) {
		this.consecutiveDayPayBandId = consecutiveDayPayBandId;
	}

	public String getPayCode() {
		return payCode;
	}

	public void setPayCode(String payCode) {
		this.payCode = payCode;
	}

	public String getPayRateSrc() {
		return payRateSrc;
	}

	public void setPayRateSrc(String payRateSrc) {
		this.payRateSrc = payRateSrc;
	}

	public BigDecimal getPayHours() {
		return payHours;
	}

	public void setPayHours(BigDecimal payHours) {
		this.payHours = payHours;
	}

	public BigDecimal getOtPremium() {
		return otPremium;
	}

	public void setOtPremium(BigDecimal otPremium) {
		this.otPremium = otPremium;
	}

	public String getPensionCode() {
		return pensionCode;
	}

	public void setPensionCode(String pensionCode) {
		this.pensionCode = pensionCode;
	}

	public BigDecimal getPensionHours() {
		return pensionHours;
	}

	public void setPensionHours(BigDecimal pensionHours) {
		this.pensionHours = pensionHours;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getOneIdleBreaksWeek() {
		return oneIdleBreaksWeek;
	}

	public void setOneIdleBreaksWeek(Integer oneIdleBreaksWeek) {
		this.oneIdleBreaksWeek = oneIdleBreaksWeek;
	}

}
