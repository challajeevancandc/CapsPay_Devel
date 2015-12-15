package com.capspay.dto.combo;

import java.io.Serializable;

public class FringeRuleComboDto implements Serializable {

	private static final long serialVersionUID = -2927182536976770151L;

	private Integer fringeRuleId;
	private String fringeCode;
	private String fringeDescription;

	public Integer getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Integer fringeRuleId) {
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
