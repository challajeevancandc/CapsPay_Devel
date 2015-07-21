package com.capspay.dto.combo;

import java.io.Serializable;

public class FringeRuleComboDto implements Serializable {

	private static final long serialVersionUID = -2927182536976770151L;

	private Long id;
	private String fringeCode;
	private String fringeDescription;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getFringeCode() {
		return fringeCode;
	}

	public void setFringeCode(String fringeCode) {
		this.fringeCode = fringeCode;
	}

	public String getFringeDescription() {
		return fringeDescription;
	}

	public void setFringeDescription(String fringeDescription) {
		this.fringeDescription = fringeDescription;
	}
}
