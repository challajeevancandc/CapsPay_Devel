package com.capspay.dto.combo;

import java.io.Serializable;

public class MPRulesComboDto implements Serializable {

	private static final long serialVersionUID = 3001500845832471993L;

	private Long id;
	private String mpName;
	private String description;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getMpName() {
		return mpName;
	}

	public void setMpName(String mpName) {
		this.mpName = mpName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
