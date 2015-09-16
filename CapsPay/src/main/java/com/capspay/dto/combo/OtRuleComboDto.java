package com.capspay.dto.combo;

import java.io.Serializable;

public class OtRuleComboDto implements Serializable {

	private static final long serialVersionUID = -2113690103671207864L;

	private Long ruleId;
	private String ruleName;
	private String description;

	public Long getRuleId() {
		return ruleId;
	}

	public void setRuleId(Long ruleId) {
		this.ruleId = ruleId;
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

}
