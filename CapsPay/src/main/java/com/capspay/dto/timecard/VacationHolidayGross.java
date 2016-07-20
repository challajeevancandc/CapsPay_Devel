package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class VacationHolidayGross implements Serializable {

	private static final long serialVersionUID = 7941159892786466497L;

	private BigDecimal vacationGross;
	private BigDecimal holidayGross;

	public BigDecimal getVacationGross() {
		return vacationGross;
	}

	public void setVacationGross(BigDecimal vacationGross) {
		this.vacationGross = vacationGross;
	}

	public BigDecimal getHolidayGross() {
		return holidayGross;
	}

	public void setHolidayGross(BigDecimal holidayGross) {
		this.holidayGross = holidayGross;
	}
	
}
