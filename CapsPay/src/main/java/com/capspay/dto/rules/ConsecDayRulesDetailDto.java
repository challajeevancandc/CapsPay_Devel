package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ConsecDayRulesDetailDto implements Serializable {
	
	private static final long serialVersionUID = 1L;
	
	private Long consecutiveDayRuleDetailId;
	private Long consecutiveDayRuleId;
	private Integer dayType;
	private Date effectiveDate;
	private Integer countsToConsec;
	private Integer countsToWorkweek;
	private Integer countsTo2ConsecIdle;
	private Integer includeInWklyOtTotal;
	private Integer includeDayInWklyGuar;
	private Long consecutiveDayPayBandId;
	private String payCode;
	private String payRateSrc;
	private BigDecimal payHours;
	private BigDecimal otPremium ;
	private String pensionCode;
	private BigDecimal pensionHours;
	private Integer deleted = 0;
	private Integer oneIdleBreaksWeek;
	
	
	public Long getConsecutiveDayRuleDetailId() {
		return consecutiveDayRuleDetailId;
	}

	public void setConsecutiveDayRuleDetailId(Long consecutiveDayRuleDetailId) {
		this.consecutiveDayRuleDetailId = consecutiveDayRuleDetailId;
	}

	public Long getConsecutiveDayRuleId() {
		return consecutiveDayRuleId;
	}

	public void setConsecutiveDayRuleId(Long consecutiveDayRuleId) {
		this.consecutiveDayRuleId = consecutiveDayRuleId;
	}

	public Integer getDayType() {
		return dayType;
	}

	public void setDayType(Integer dayType) {
		this.dayType = dayType;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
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

	public Long getConsecutiveDayPayBandId() {
		return consecutiveDayPayBandId;
	}

	public void setConsecutiveDayPayBandId(Long consecutiveDayPayBandId) {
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
