package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnGarnishmentWorkPeriod implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long eorEmployeeId;

	private String workStartDate;

	private String workEndDate;

	private Integer workPeriod;

	private BigDecimal periodGarnishmentAmount = BigDecimal.ZERO;

	private int garnishmentWorkWeek;

	public Long getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Long eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public Integer getWorkPeriod() {
		return workPeriod;
	}

	public void setWorkPeriod(Integer workPeriod) {
		this.workPeriod = workPeriod;
	}

	public BigDecimal getPeriodGarnishmentAmount() {
		return periodGarnishmentAmount;
	}

	public void setPeriodGarnishmentAmount(BigDecimal periodGarnishmentAmount) {
		this.periodGarnishmentAmount = periodGarnishmentAmount;
	}

	public int getGarnishmentWorkWeek() {
		return garnishmentWorkWeek;
	}

	public void setGarnishmentWorkWeek(int garnishmentWorkWeek) {
		this.garnishmentWorkWeek = garnishmentWorkWeek;
	}

}
