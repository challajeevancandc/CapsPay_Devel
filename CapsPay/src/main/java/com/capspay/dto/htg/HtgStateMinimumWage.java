package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgStateMinimumWage implements Serializable {

	private static final long serialVersionUID = 5600626001650832916L;

	private String effectiveDate;
	private String stateCode;
	private Integer locationId = 0;
	private BigDecimal minimumWage;
	private BigDecimal dailyMinWageExempt;
	private BigDecimal weeklyMinWageExempt;

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getStateCode() {
		return stateCode;
	}

	public void setStateCode(String stateCode) {
		this.stateCode = stateCode;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public BigDecimal getMinimumWage() {
		return minimumWage;
	}

	public void setMinimumWage(BigDecimal minimumWage) {
		this.minimumWage = minimumWage;
	}

	public BigDecimal getDailyMinWageExempt() {
		return dailyMinWageExempt;
	}

	public void setDailyMinWageExempt(BigDecimal dailyMinWageExempt) {
		this.dailyMinWageExempt = dailyMinWageExempt;
	}

	public BigDecimal getWeeklyMinWageExempt() {
		return weeklyMinWageExempt;
	}

	public void setWeeklyMinWageExempt(BigDecimal weeklyMinWageExempt) {
		this.weeklyMinWageExempt = weeklyMinWageExempt;
	}
}
