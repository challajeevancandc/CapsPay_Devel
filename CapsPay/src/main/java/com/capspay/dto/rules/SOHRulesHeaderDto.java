package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;

public class SOHRulesHeaderDto implements Serializable {

	private static final long serialVersionUID = 6505298466888752027L;

	private Integer sohRuleHeaderId;
	private Integer sohRuleId;
	private String effectiveDate;
	private BigDecimal elapsedHours;
	private BigDecimal minimumWage;
	private Integer deleted = 0;
	private String workState;
	private Long locationId;

	public Integer getSohRuleHeaderId() {
		return sohRuleHeaderId;
	}

	public void setSohRuleHeaderId(Integer sohRuleHeaderId) {
		this.sohRuleHeaderId = sohRuleHeaderId;
	}

	public Integer getSohRuleId() {
		return sohRuleId;
	}

	public void setSohRuleId(Integer sohRuleId) {
		this.sohRuleId = sohRuleId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getElapsedHours() {
		return elapsedHours;
	}

	public void setElapsedHours(BigDecimal elapsedHours) {
		this.elapsedHours = elapsedHours;
	}

	public BigDecimal getMinimumWage() {
		return minimumWage;
	}

	public void setMinimumWage(BigDecimal minimumWage) {
		this.minimumWage = minimumWage;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public Long getLocationId() {
		return locationId;
	}

	public void setLocationId(Long locationId) {
		this.locationId = locationId;
	}

}