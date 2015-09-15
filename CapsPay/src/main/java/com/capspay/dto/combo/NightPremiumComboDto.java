package com.capspay.dto.combo;

import java.io.Serializable;

public class NightPremiumComboDto implements Serializable {

	private static final long serialVersionUID = 6831869285426532046L;

	private Long nightPremiumId;
	private String nightPremiumName;
	private String description;

	public Long getNightPremiumId() {
		return nightPremiumId;
	}

	public void setNightPremiumId(Long nightPremiumId) {
		this.nightPremiumId = nightPremiumId;
	}

	public String getNightPremiumName() {
		return nightPremiumName;
	}

	public void setNightPremiumName(String nightPremiumName) {
		this.nightPremiumName = nightPremiumName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
