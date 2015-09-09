package com.capspay.dto.combo;

import java.io.Serializable;

public class ChangeOfDayComboDto implements Serializable {

	private static final long serialVersionUID = -7890694232653555528L;

	private Long changeOfDayId;
	private String ruleName;
	private String description;

	public Long getChangeOfDayId() {
		return changeOfDayId;
	}

	public void setChangeOfDayId(Long changeOfDayId) {
		this.changeOfDayId = changeOfDayId;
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
