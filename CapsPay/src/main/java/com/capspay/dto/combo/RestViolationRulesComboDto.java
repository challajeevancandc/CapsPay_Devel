package com.capspay.dto.combo;

import java.io.Serializable;

public class RestViolationRulesComboDto implements Serializable {

	private static final long serialVersionUID = 8968721146689846768L;

	private Long restViolationRuleId;
	private String ruleName;
	private String description;


	public Long getRestViolationRuleId() {
		return restViolationRuleId;
	}

	public void setRestViolationRuleId(Long restViolationRuleId) {
		this.restViolationRuleId = restViolationRuleId;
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
