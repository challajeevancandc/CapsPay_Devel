package com.capspay.dto.combo;

import java.io.Serializable;

public class NightPremiumComboDto implements Serializable {

	private static final long serialVersionUID = 6831869285426532046L;

	private Integer nightPremiumId;
	private String ruleName;
	private String description;

	public Integer getNightPremiumId() {
		return nightPremiumId;
	}

	public void setNightPremiumId(Integer nightPremiumId) {
		this.nightPremiumId = nightPremiumId;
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
