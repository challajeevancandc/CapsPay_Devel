package com.capspay.dto.combo;

import java.io.Serializable;

public class OtLongDayRuleComboDto implements Serializable {

	private static final long serialVersionUID = -4089261802243043532L;

	private Integer id;
	private String longDayName;
	private String description;

	public Integer getId() {
		return id;
	}

	public void setId(Integer id) {
		this.id = id;
	}

	public String getLongDayName() {
		return longDayName;
	}

	public void setLongDayName(String longDayName) {
		this.longDayName = longDayName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}
}
