package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class HtgCdRule implements Serializable {

	private static final long serialVersionUID = 1L;

	private int cdRuleId;

	private String ruleName;

	private String unWorkedDayType;

	private String workZone;

	private Date effectiveDate;

	private int isAnyIdleDayBreakWeek;

	private int mustWorkBefore;

	private int mustWorkAfter;

	private int isIdleBeforeOrAfter;

	private int isDay1To5;

	private BigDecimal roundingMinutes = BigDecimal.ZERO;

	private Integer consecutiveDayPayBandId;

	private int isWork;

	private int isCountsToConsec;

	private int isCountsToWorkWeek;

	private int isCountsToConsecIdle;

	private int isIncludeInWeeklyOt;

	private int isIncludeDayInWeeklyGuar;

	private String payBand;

	private String payCode;

	private String payRateSource;

	private BigDecimal payHours = BigDecimal.ZERO;

	private BigDecimal otPremium = BigDecimal.ZERO;

	private String pensionCode;

	private BigDecimal pensionHours = BigDecimal.ZERO;

	public int getCdRuleId() {
		return cdRuleId;
	}

	public void setCdRuleId(int cdRuleId) {
		this.cdRuleId = cdRuleId;
	}

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}

	public String getUnWorkedDayType() {
		return unWorkedDayType;
	}

	public void setUnWorkedDayType(String unWorkedDayType) {
		this.unWorkedDayType = unWorkedDayType;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public int getIsAnyIdleDayBreakWeek() {
		return isAnyIdleDayBreakWeek;
	}

	public void setIsAnyIdleDayBreakWeek(int isAnyIdleDayBreakWeek) {
		this.isAnyIdleDayBreakWeek = isAnyIdleDayBreakWeek;
	}

	public int getMustWorkBefore() {
		return mustWorkBefore;
	}

	public void setMustWorkBefore(int mustWorkBefore) {
		this.mustWorkBefore = mustWorkBefore;
	}

	public int getMustWorkAfter() {
		return mustWorkAfter;
	}

	public void setMustWorkAfter(int mustWorkAfter) {
		this.mustWorkAfter = mustWorkAfter;
	}

	public int getIsIdleBeforeOrAfter() {
		return isIdleBeforeOrAfter;
	}

	public void setIsIdleBeforeOrAfter(int isIdleBeforeOrAfter) {
		this.isIdleBeforeOrAfter = isIdleBeforeOrAfter;
	}

	public int getIsDay1To5() {
		return isDay1To5;
	}

	public void setIsDay1To5(int isDay1To5) {
		this.isDay1To5 = isDay1To5;
	}

	public BigDecimal getRoundingMinutes() {
		return roundingMinutes;
	}

	public void setRoundingMinutes(BigDecimal roundingMinutes) {
		this.roundingMinutes = roundingMinutes;
	}

	public Integer getConsecutiveDayPayBandId() {
		return consecutiveDayPayBandId;
	}

	public void setConsecutiveDayPayBandId(Integer consecutiveDayPayBandId) {
		this.consecutiveDayPayBandId = consecutiveDayPayBandId;
	}

	public int getIsWork() {
		return isWork;
	}

	public void setIsWork(int isWork) {
		this.isWork = isWork;
	}

	public int getIsCountsToConsec() {
		return isCountsToConsec;
	}

	public void setIsCountsToConsec(int isCountsToConsec) {
		this.isCountsToConsec = isCountsToConsec;
	}

	public int getIsCountsToWorkWeek() {
		return isCountsToWorkWeek;
	}

	public void setIsCountsToWorkWeek(int isCountsToWorkWeek) {
		this.isCountsToWorkWeek = isCountsToWorkWeek;
	}

	public int getIsCountsToConsecIdle() {
		return isCountsToConsecIdle;
	}

	public void setIsCountsToConsecIdle(int isCountsToConsecIdle) {
		this.isCountsToConsecIdle = isCountsToConsecIdle;
	}

	public int getIsIncludeInWeeklyOt() {
		return isIncludeInWeeklyOt;
	}

	public void setIsIncludeInWeeklyOt(int isIncludeInWeeklyOt) {
		this.isIncludeInWeeklyOt = isIncludeInWeeklyOt;
	}

	public int getIsIncludeDayInWeeklyGuar() {
		return isIncludeDayInWeeklyGuar;
	}

	public void setIsIncludeDayInWeeklyGuar(int isIncludeDayInWeeklyGuar) {
		this.isIncludeDayInWeeklyGuar = isIncludeDayInWeeklyGuar;
	}

	public String getPayBand() {
		return payBand;
	}

	public void setPayBand(String payBand) {
		this.payBand = payBand;
	}

	public String getPayCode() {
		return payCode;
	}

	public void setPayCode(String payCode) {
		this.payCode = payCode;
	}

	public String getPayRateSource() {
		return payRateSource;
	}

	public void setPayRateSource(String payRateSource) {
		this.payRateSource = payRateSource;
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

}
