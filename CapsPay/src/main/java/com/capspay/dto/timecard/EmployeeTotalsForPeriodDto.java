package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class EmployeeTotalsForPeriodDto implements Serializable {

	private static final long serialVersionUID = -673445800826207233L;

	private Long timecardHeaderId;
	private Integer workPeriod;
	private String wageType;
	private BigDecimal payAmount;
	private Integer isCalculatedOnPresumedSalary;

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getWorkPeriod() {
		return workPeriod;
	}

	public void setWorkPeriod(Integer workPeriod) {
		this.workPeriod = workPeriod;
	}

	public String getWageType() {
		return wageType;
	}

	public void setWageType(String wageType) {
		this.wageType = wageType;
	}

	public BigDecimal getPayAmount() {
		return payAmount;
	}

	public void setPayAmount(BigDecimal payAmount) {
		this.payAmount = payAmount;
	}

	public Integer getIsCalculatedOnPresumedSalary() {
		return isCalculatedOnPresumedSalary;
	}

	public void setIsCalculatedOnPresumedSalary(Integer isCalculatedOnPresumedSalary) {
		this.isCalculatedOnPresumedSalary = isCalculatedOnPresumedSalary;
	}
}
