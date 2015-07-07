package com.capspay.dto.combo;

import java.io.Serializable;

public class GLAccountComboDto implements Serializable {

	private static final long serialVersionUID = -2625617399049348070L;

	private String glAcct;
	private String description;

	public String getGlAcct() {
		return glAcct;
	}

	public void setGlAcct(String glAcct) {
		this.glAcct = glAcct;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
