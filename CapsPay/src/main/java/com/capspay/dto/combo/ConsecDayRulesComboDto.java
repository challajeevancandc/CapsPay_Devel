package com.capspay.dto.combo;

import java.io.Serializable;

public class ConsecDayRulesComboDto implements Serializable {

	private static final long serialVersionUID = 3845817997630462763L;

	private Integer consecutiveDayRuleId;
	private String consecutiveDayRuleName;
	private String description;
	private Integer any2IdleDaysBreakWk;

	public Integer getConsecutiveDayRuleId() {
		return consecutiveDayRuleId;
	}

	public void setConsecutiveDayRuleId(Integer consecutiveDayRuleId) {
		this.consecutiveDayRuleId = consecutiveDayRuleId;
	}

	public String getConsecutiveDayRuleName() {
		return consecutiveDayRuleName;
	}

	public void setConsecutiveDayRuleName(String consecutiveDayRuleName) {
		this.consecutiveDayRuleName = consecutiveDayRuleName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getAny2IdleDaysBreakWk() {
		return any2IdleDaysBreakWk;
	}

	public void setAny2IdleDaysBreakWk(Integer any2IdleDaysBreakWk) {
		this.any2IdleDaysBreakWk = any2IdleDaysBreakWk;
	}

}
