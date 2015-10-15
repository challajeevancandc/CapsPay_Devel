package com.capspay.dto.combo;

import java.io.Serializable;

public class ConsecDayPayBandComboDto implements Serializable {

	private static final long serialVersionUID = 8358415574067607121L;

	private Long consecutiveDayPayBandId;
	private String payBandName;
	private String description;


	public Long getConsecutiveDayPayBandId() {
		return consecutiveDayPayBandId;
	}

	public void setConsecutiveDayPayBandId(Long consecutiveDayPayBandId) {
		this.consecutiveDayPayBandId = consecutiveDayPayBandId;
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
