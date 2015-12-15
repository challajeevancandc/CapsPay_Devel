package com.capspay.dto.combo;

import java.io.Serializable;

public class MPRulesComboDto implements Serializable {

	private static final long serialVersionUID = 3001500845832471993L;

	private Integer mpRuleId;
	private String mpName;
	private String description;

	public Integer getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Integer mpRuleId) {
		this.mpRuleId = mpRuleId;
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
