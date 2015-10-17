package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "hg_consec_day_rule_detail")
public class ConsecDayRulesDetail implements Serializable {

	private static final long serialVersionUID = 2257461235375373472L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_consec_day_rule_detail")
	private Long consecutiveDayRuleDetailId;
	
	@Column(name = "idhg_consec_day_rule")
	private Long consecutiveDayRuleId;
	
	@Column(name = "day_type")
	private Integer dayType;
	
	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "counts_to_consec")
	private Integer countsToConsec;
	
	@Column(name = "counts_to_workweek")
	private Integer countsToWorkweek;
	
	@Column(name = "counts_to_2_consec_idle")
	private Integer countsTo2ConsecIdle;
	
	@Column(name = "include_in_wkly_ot_total")
	private Integer includeInWklyOtTotal;
	
	@Column(name = "include_day_in_wkly_guar")
	private Integer includeDayInWklyGuar;
	
	@Column(name = "idconsec_day_pay_band")
	private Long consecutiveDayPayBandId;
	
	@Column(name = "pay_code")
	private String payCode;
	
	@Column(name = "pay_rate_src")
	private String payRateSrc;
	
	@Column(name = "pay_hours")
	private BigDecimal payHours;
	
	@Column(name = "ot_premium")
	private BigDecimal otPremium ;
	
	@Column(name = "pension_code")
	private String pensionCode;
	
	@Column(name = "pension_hours")
	private BigDecimal pensionHours;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;
	
	@Column(name = "one_idle_breaks_wk")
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
