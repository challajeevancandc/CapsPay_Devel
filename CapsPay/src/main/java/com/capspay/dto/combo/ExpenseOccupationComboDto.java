package com.capspay.dto.combo;

import java.io.Serializable;

public class ExpenseOccupationComboDto implements Serializable {

	private static final long serialVersionUID = 6490385670347530881L;

	private Integer occupationId;
	private String occupationCode;
	private String description;

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}