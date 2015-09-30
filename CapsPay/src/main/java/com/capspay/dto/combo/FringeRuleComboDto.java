package com.capspay.dto.combo;

import java.io.Serializable;

public class FringeRuleComboDto implements Serializable {

	private static final long serialVersionUID = -2927182536976770151L;

	private Long fringeRuleId;
	private String fringeCode;
	private String fringeDescription;

	public Long getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Long fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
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
