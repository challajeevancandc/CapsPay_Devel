package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Hg_Consec_Day_Rule_Detail")
public class ConsecDayRulesDetail implements Serializable {

	private static final long serialVersionUID = 2257461235375373472L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Hg_Consec_Day_Rule_Detail_Id")
	private Integer consecutiveDayRuleDetailId;

	@Column(name = "Hg_Consec_Day_Rule_Id")
	private Integer consecutiveDayRuleId;

	@Column(name = "Day_Type")
	private Integer dayType;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Is_Counts_To_Consec")
	private Integer countsToConsec;

	@Column(name = "Is_Counts_To_Workweek")
	private Integer countsToWorkweek;

	@Column(name = "Is_Counts_To_2_Consec_Idle")
	private Integer countsTo2ConsecIdle;

	@Column(name = "Is_Include_In_Wkly_Ot_Total")
	private Integer includeInWklyOtTotal;

	@Column(name = "Is_Include_Day_In_Wkly_Guar")
	private Integer includeDayInWklyGuar;

	@Column(name = "Consec_Day_Pay_Band_Id")
	private Integer consecutiveDayPayBandId;

	@Column(name = "Pay_Code")
	private String payCode;

	@Column(name = "Pay_Rate_Src")
	private String payRateSrc;

	@Column(name = "Pay_Hours")
	private BigDecimal payHours;

	@Column(name = "Ot_Premium")
	private BigDecimal otPremium;

	@Column(name = "Pension_Code")
	private String pensionCode;

	@Column(name = "Pension_Hours")
	private BigDecimal pensionHours;

	@Column(name = "Is_Deleted")
	private Integer deleted;

/*	@Column(name = "one_idle_breaks_wk")
	private Integer oneIdleBreaksWeek;*/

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

/*	public Integer getOneIdleBreaksWeek() {
		return oneIdleBreaksWeek;
	}

	public void setOneIdleBreaksWeek(Integer oneIdleBreaksWeek) {
		this.oneIdleBreaksWeek = oneIdleBreaksWeek;
	}*/

}
