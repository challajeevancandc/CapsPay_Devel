package com.capspay.dto.combo;

import java.io.Serializable;

public class ConsecDayPayBandComboDto implements Serializable {

	private static final long serialVersionUID = 8358415574067607121L;

	private Long id;
	private String payBandName;
	private String description;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getPayBandName() {
		return payBandName;
	}

	public void setPayBandName(String payBandName) {
		this.payBandName = payBandName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
