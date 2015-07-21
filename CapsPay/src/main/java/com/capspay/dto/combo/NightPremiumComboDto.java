package com.capspay.dto.combo;

import java.io.Serializable;

public class NightPremiumComboDto implements Serializable {

	private static final long serialVersionUID = 6831869285426532046L;

	private Long id;
	private String npName;
	private String description;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getNpName() {
		return npName;
	}

	public void setNpName(String npName) {
		this.npName = npName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
