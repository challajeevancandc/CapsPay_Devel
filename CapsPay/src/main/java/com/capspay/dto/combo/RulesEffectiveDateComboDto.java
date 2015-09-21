package com.capspay.dto.combo;

import java.io.Serializable;

public class RulesEffectiveDateComboDto implements Serializable {

	private static final long serialVersionUID = 3492721711499991141L;

	private Integer id;
	private String effectiveDate;

	public Integer getId() {
		return id;
	}

	public void setId(Integer id) {
		this.id = id;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}
}
