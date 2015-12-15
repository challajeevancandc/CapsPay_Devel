package com.capspay.dto.combo;

import java.io.Serializable;

public class HolidayDefinitionComboDto implements Serializable {

	private static final long serialVersionUID = 8834608386752994607L;

	private Integer holidayDefinitionId;
	private String holidayCode;
	private String holidayName;
	private String holidayOrder;


	public Integer getHolidayDefinitionId() {
		return holidayDefinitionId;
	}

	public void setHolidayDefinitionId(Integer holidayDefinitionId) {
		this.holidayDefinitionId = holidayDefinitionId;
	}

	public String getHolidayCode() {
		return holidayCode;
	}

	public void setHolidayCode(String holidayCode) {
		this.holidayCode = holidayCode;
	}

	public String getHolidayName() {
		return holidayName;
	}

	public void setHolidayName(String holidayName) {
		this.holidayName = holidayName;
	}

	public String getHolidayOrder() {
		return holidayOrder;
	}

	public void setHolidayOrder(String holidayOrder) {
		this.holidayOrder = holidayOrder;
	}

}
