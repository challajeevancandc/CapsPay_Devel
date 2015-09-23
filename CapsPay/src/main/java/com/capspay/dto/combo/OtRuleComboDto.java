package com.capspay.dto.combo;

import java.io.Serializable;

public class OtRuleComboDto implements Serializable {

	private static final long serialVersionUID = -2113690103671207864L;

	private Long otRuleId;
	private String otRuleName;
	private String description;
	
	public Long getOtRuleId() {
		return otRuleId;
	}

	public void setOtRuleId(Long otRuleId) {
		this.otRuleId = otRuleId;
	}

	public String getOtRuleName() {
		return otRuleName;
	}

	public void setOtRuleName(String otRuleName) {
		this.otRuleName = otRuleName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
