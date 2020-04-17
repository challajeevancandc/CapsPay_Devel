package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgSohRule implements Serializable {

	private static final long serialVersionUID = -4537692932314248740L;

	private int sohRuleId;
	private String ruleName;
	private String description;

	// Header
	private String effectiveDate;
	private BigDecimal minimumWage = BigDecimal.ZERO;
	private BigDecimal elapsedHours = BigDecimal.ZERO;

	public int getSohRuleId() {
		return sohRuleId;
	}

	public void setSohRuleId(int sohRuleId) {
		this.sohRuleId = sohRuleId;
	}

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getMinimumWage() {
		return minimumWage;
	}

	public void setMinimumWage(BigDecimal minimumWage) {
		this.minimumWage = minimumWage;
	}

	public BigDecimal getElapsedHours() {
		return elapsedHours;
	}

	public void setElapsedHours(BigDecimal elapsedHours) {
		this.elapsedHours = elapsedHours;
	}

}