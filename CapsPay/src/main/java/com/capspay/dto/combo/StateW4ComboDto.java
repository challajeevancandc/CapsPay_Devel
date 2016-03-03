package com.capspay.dto.combo;

import java.io.Serializable;

public class StateW4ComboDto implements Serializable {

	private static final long serialVersionUID = 7767645243968130915L;

	private String abbreviation;
	private String  state;
	private String effectiveDate;
	public String getAbbreviation() {
		return abbreviation;
	}
	public void setAbbreviation(String abbreviation) {
		this.abbreviation = abbreviation;
	}
	public String getState() {
		return state;
	}
	public void setState(String state) {
		this.state = state;
	}
	public String getEffectiveDate() {
		return effectiveDate;
	}
	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}
}
