package com.capspay.dto.combo;

import java.io.Serializable;

public class HolidayDefinitionComboDto implements Serializable {

	private static final long serialVersionUID = 8834608386752994607L;

	private Long id;
	private String holidayCode;
	private String holidayName;
	private String holidayOrder;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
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
