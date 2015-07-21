package com.capspay.dto.combo;

import java.io.Serializable;

public class ChangeOfDayComboDto implements Serializable {

	private static final long serialVersionUID = -7890694232653555528L;

	private Long id;
	private String ruleName;
	private String description;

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

}
