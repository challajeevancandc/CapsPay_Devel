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
@Table(name = "hg_consec_day_pay_band_detail")
public class ConsecDayPayBandDetail implements Serializable {

	private static final long serialVersionUID = -6379547472346784389L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idconsec_day_pay_band_detail")
	private Long consecutiveDayPayBandDetailId;
	
	@Column(name = "idconsec_day_pay_band")
	private Long consecutiveDayPayBandId;
	
	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "band_num")
	private Integer bandNumber;
	
	@Column(name = "band_repeat_count")
	private Integer bandRepeatCount;
	
	@Column(name = "elapsed_hrs")
	private BigDecimal elapsedHours;
	
	@Column(name = "from_time")
	private BigDecimal fromTime;
	
	@Column(name = "to_time")
	private BigDecimal toTime;
	
	@Column(name = "pay_code")
	private String payCode;
	
	@Column(name = "pay_rate_src")
	private String payRateSrc;
	
	@Column(name = "pay_hours")
	private BigDecimal payHours;
	
	@Column(name = "pension_code")
	private String pensionCode;
	
	@Column(name = "pension_hours")
	private BigDecimal pensionHours;
	
	@Column(name = "Deleted")
	private Integer deleted;

	
	public Long getConsecutiveDayPayBandDetailId() {
		return consecutiveDayPayBandDetailId;
	}

	public void setConsecutiveDayPayBandDetailId(Long consecutiveDayPayBandDetailId) {
		this.consecutiveDayPayBandDetailId = consecutiveDayPayBandDetailId;
	}

	public Long getConsecutiveDayPayBandId() {
		return consecutiveDayPayBandId;
	}

	public void setConsecutiveDayPayBandId(Long consecutiveDayPayBandId) {
		this.consecutiveDayPayBandId = consecutiveDayPayBandId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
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
