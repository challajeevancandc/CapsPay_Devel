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
@Table(name = "Hg_Consec_Day_Pay_Band_Detail")
public class ConsecDayPayBandDetail implements Serializable {

	private static final long serialVersionUID = -6379547472346784389L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Consec_Day_Pay_Band_Detail_Id")
	private Integer consecutiveDayPayBandDetailId;

	@Column(name = "Consec_Day_Pay_Band_Id")
	private Integer consecutiveDayPayBandId;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Band_Num")
	private Integer bandNumber;

	@Column(name = "Band_Repeat_Count")
	private Integer bandRepeatCount;

	@Column(name = "Elapsed_Hrs")
	private BigDecimal elapsedHours;

	@Column(name = "From_Time")
	private BigDecimal fromTime;

	@Column(name = "To_Time")
	private BigDecimal toTime;

	@Column(name = "Pay_Code")
	private String payCode;

	@Column(name = "Pay_Rate_Src")
	private String payRateSrc;

	@Column(name = "Pay_Hours")
	private BigDecimal payHours;

	@Column(name = "Pension_Code")
	private String pensionCode;

	@Column(name = "Pension_Hours")
	private BigDecimal pensionHours;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	public Integer getConsecutiveDayPayBandDetailId() {
		return consecutiveDayPayBandDetailId;
	}

	public void setConsecutiveDayPayBandDetailId(Integer consecutiveDayPayBandDetailId) {
		this.consecutiveDayPayBandDetailId = consecutiveDayPayBandDetailId;
	}

	public Integer getConsecutiveDayPayBandId() {
		return consecutiveDayPayBandId;
	}

	public void setConsecutiveDayPayBandId(Integer consecutiveDayPayBandId) {
		this.consecutiveDayPayBandId = consecutiveDayPayBandId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Integer getBandNumber() {
		return bandNumber;
	}

	public void setBandNumber(Integer bandNumber) {
		this.bandNumber = bandNumber;
	}

	public Integer getBandRepeatCount() {
		return bandRepeatCount;
	}

	public void setBandRepeatCount(Integer bandRepeatCount) {
		this.bandRepeatCount = bandRepeatCount;
	}

	public BigDecimal getElapsedHours() {
		return elapsedHours;
	}

	public void setElapsedHours(BigDecimal elapsedHours) {
		this.elapsedHours = elapsedHours;
	}

	public BigDecimal getFromTime() {
		return fromTime;
	}

	public void setFromTime(BigDecimal fromTime) {
		this.fromTime = fromTime;
	}

	public BigDecimal getToTime() {
		return toTime;
	}

	public void setToTime(BigDecimal toTime) {
		this.toTime = toTime;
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

}
