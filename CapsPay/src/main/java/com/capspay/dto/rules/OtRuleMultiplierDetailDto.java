package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;

public class OtRuleMultiplierDetailDto implements Serializable {
	
	private static final long serialVersionUID = 6642638532440701859L;

	private Integer otRuleDetailId;
	private Long ruleMultiplierDetailId;
	private Integer ruleSortIndex;
	private BigDecimal ruleMultiplier;
	private BigDecimal ruleHours;

	public Integer getOtRuleDetailId() {
		return otRuleDetailId;
	}

	public void setOtRuleDetailId(Integer otRuleDetailId) {
		this.otRuleDetailId = otRuleDetailId;
	}

	public Long getRuleMultiplierDetailId() {
		return ruleMultiplierDetailId;
	}

	public void setRuleMultiplierDetailId(Long ruleMultiplierDetailId) {
		this.ruleMultiplierDetailId = ruleMultiplierDetailId;
	}

	public Integer getRuleSortIndex() {
		return ruleSortIndex;
	}

	public void setRuleSortIndex(Integer ruleSortIndex) {
		this.ruleSortIndex = ruleSortIndex;
	}

	public BigDecimal getRuleMultiplier() {
		return ruleMultiplier;
	}

	public void setRuleMultiplier(BigDecimal ruleMultiplier) {
		this.ruleMultiplier = ruleMultiplier;
	}

	public BigDecimal getRuleHours() {
		return ruleHours;
	}

	public void setRuleHours(BigDecimal ruleHours) {
		this.ruleHours = ruleHours;
	}

}
