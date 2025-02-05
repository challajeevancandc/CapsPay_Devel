package com.capspay.dto.combo;

import java.io.Serializable;

public class OtRuleComboDto implements Serializable {

	private static final long serialVersionUID = -2113690103671207864L;

	private Integer otRuleId;
	private String otRuleName;
	private String description;
	
	public Integer getOtRuleId() {
		return otRuleId;
	}

	public void setOtRuleId(Integer otRuleId) {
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
