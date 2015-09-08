package com.capspay.dto.combo;

import java.io.Serializable;

public class GLAccountComboDto implements Serializable {

	private static final long serialVersionUID = -2625617399049348070L;

	private String glAccount;
	private String description;

	public String getGlAccount() {
		return glAccount;
	}

	public void setGlAccount(String glAccount) {
		this.glAccount = glAccount;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
