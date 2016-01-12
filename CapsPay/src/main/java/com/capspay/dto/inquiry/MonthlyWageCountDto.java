package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class MonthlyWageCountDto implements Serializable {

	private static final long serialVersionUID = -1999034007257976885L;

	private String workState;
	private BigDecimal monthToDateGross;
	private Long monthToDateCount;

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public BigDecimal getMonthToDateGross() {
		return monthToDateGross;
	}

	public void setMonthToDateGross(BigDecimal monthToDateGross) {
		this.monthToDateGross = monthToDateGross;
	}

	public Long getMonthToDateCount() {
		return monthToDateCount;
	}

	public void setMonthToDateCount(Long monthToDateCount) {
		this.monthToDateCount = monthToDateCount;
	}

}
