package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class CrewTimecardEmployeeDetails implements Serializable {

	private static final long serialVersionUID = 6469430859750935024L;
	
	private BigDecimal weeklyWorkedHours;

	public BigDecimal getWeeklyWorkedHours() {
		return weeklyWorkedHours;
	}

	public void setWeeklyWorkedHours(BigDecimal weeklyWorkedHours) {
		this.weeklyWorkedHours = weeklyWorkedHours;
	} 
}
