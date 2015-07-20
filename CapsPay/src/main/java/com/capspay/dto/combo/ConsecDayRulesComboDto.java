package com.capspay.dto.combo;

import java.io.Serializable;

public class ConsecDayRulesComboDto implements Serializable {

	private static final long serialVersionUID = 3845817997630462763L;

	private Long id;
	private String ruleName;
	private String description;
	private Integer any2IdleDaysBreakWk;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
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

	public Integer getAny2IdleDaysBreakWk() {
		return any2IdleDaysBreakWk;
	}

	public void setAny2IdleDaysBreakWk(Integer any2IdleDaysBreakWk) {
		this.any2IdleDaysBreakWk = any2IdleDaysBreakWk;
	}

}
