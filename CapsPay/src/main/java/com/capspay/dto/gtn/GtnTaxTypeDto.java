package com.capspay.dto.gtn;

import java.io.Serializable;

public class GtnTaxTypeDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private String taxType;

	private String description;

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
