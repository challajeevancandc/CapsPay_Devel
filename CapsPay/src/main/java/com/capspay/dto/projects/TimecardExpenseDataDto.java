package com.capspay.dto.projects;

import java.io.Serializable;
import java.math.BigDecimal;

public class TimecardExpenseDataDto implements Serializable {

	private static final long serialVersionUID = -1541332377524293602L;

	private Long timecardHeaderId;
	private BigDecimal totalExpenses;
	private BigDecimal totalGross;
	private Integer timecardTypeId;

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public BigDecimal getTotalExpenses() {
		return totalExpenses;
	}

	public void setTotalExpenses(BigDecimal totalExpenses) {
		this.totalExpenses = totalExpenses;
	}

	public BigDecimal getTotalGross() {
		return totalGross;
	}

	public void setTotalGross(BigDecimal totalGross) {
		this.totalGross = totalGross;
	}

	public Integer getTimecardTypeId() {
		return timecardTypeId;
	}

	public void setTimecardTypeId(Integer timecardTypeId) {
		this.timecardTypeId = timecardTypeId;
	}

}
