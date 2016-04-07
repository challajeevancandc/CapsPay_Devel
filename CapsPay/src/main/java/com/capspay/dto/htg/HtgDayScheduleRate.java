package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgDayScheduleRate implements Serializable {

	private static final long serialVersionUID = 1L;

	private int scheduleOccupationId;
	
	private BigDecimal scaleRate = BigDecimal.ZERO;
	private BigDecimal hourlyScaleRate = BigDecimal.ZERO;
	private BigDecimal hourlyScaleOtRate = BigDecimal.ZERO;

	private BigDecimal distantScaleRate = BigDecimal.ZERO;
	private BigDecimal distantScheduleScaleRate = BigDecimal.ZERO;
	private BigDecimal distantScheduleScaleOtRate = BigDecimal.ZERO;
	
	private BigDecimal prodFee = BigDecimal.ZERO;
	private BigDecimal distantProdFee = BigDecimal.ZERO;
	private BigDecimal benefitHourlyScaleRate = BigDecimal.ZERO;
	private String prodFeeUnits;
	private BigDecimal maxBasicHourlyRate = BigDecimal.ZERO;

	public int getScheduleOccupationId() {
		return scheduleOccupationId;
	}

	public void setScheduleOccupationId(int scheduleOccupationId) {
		this.scheduleOccupationId = scheduleOccupationId;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}

	public BigDecimal getHourlyScaleOtRate() {
		return hourlyScaleOtRate;
	}

	public void setHourlyScaleOtRate(BigDecimal hourlyScaleOtRate) {
		this.hourlyScaleOtRate = hourlyScaleOtRate;
	}

	public BigDecimal getDistantScheduleScaleRate() {
		return distantScheduleScaleRate;
	}

	public void setDistantScheduleScaleRate(BigDecimal distantScheduleScaleRate) {
		this.distantScheduleScaleRate = distantScheduleScaleRate;
	}

	public BigDecimal getDistantScheduleScaleOtRate() {
		return distantScheduleScaleOtRate;
	}

	public void setDistantScheduleScaleOtRate(BigDecimal distantScheduleScaleOtRate) {
		this.distantScheduleScaleOtRate = distantScheduleScaleOtRate;
	}

	public BigDecimal getProdFee() {
		return prodFee;
	}

	public void setProdFee(BigDecimal prodFee) {
		this.prodFee = prodFee;
	}

	public BigDecimal getDistantProdFee() {
		return distantProdFee;
	}

	public void setDistantProdFee(BigDecimal distantProdFee) {
		this.distantProdFee = distantProdFee;
	}

	public BigDecimal getBenefitHourlyScaleRate() {
		return benefitHourlyScaleRate;
	}

	public void setBenefitHourlyScaleRate(BigDecimal benefitHourlyScaleRate) {
		this.benefitHourlyScaleRate = benefitHourlyScaleRate;
	}

	public String getProdFeeUnits() {
		return prodFeeUnits;
	}

	public void setProdFeeUnits(String prodFeeUnits) {
		this.prodFeeUnits = prodFeeUnits;
	}

	public BigDecimal getMaxBasicHourlyRate() {
		return maxBasicHourlyRate;
	}

	public void setMaxBasicHourlyRate(BigDecimal maxBasicHourlyRate) {
		this.maxBasicHourlyRate = maxBasicHourlyRate;
	}

	public BigDecimal getDistantScaleRate() {
		return distantScaleRate;
	}

	public void setDistantScaleRate(BigDecimal distantScaleRate) {
		this.distantScaleRate = distantScaleRate;
	}

}
