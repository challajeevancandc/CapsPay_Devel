package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;

public class ConsecDayPayBandDetailDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer consecutiveDayPayBandDetailId;
	private Integer consecutiveDayPayBandId;
	private String effectiveDate;
	private Integer bandNumber;
	private Integer bandRepeatCount;
	private BigDecimal elapsedHours;
	private BigDecimal fromTime;
	private BigDecimal toTime;
	private String payCode;
	private String payRateSrc;
	private BigDecimal payHours;
	private String pensionCode;
	private BigDecimal pensionHours;
	private Integer deleted = 0;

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
