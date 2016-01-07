package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class MonthlyWageCountDto implements Serializable {

	private static final long serialVersionUID = 8094574632086916850L;

    private String workStartDate;
    private String workEndDate;
    private String checkDateFrom;
    private String checkDateTo;
    private String workState;
    private BigDecimal monthToDateGross;
    private BigDecimal monthToDateCount;
    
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
	public String getCheckDateFrom() {
		return checkDateFrom;
	}
	public void setCheckDateFrom(String checkDateFrom) {
		this.checkDateFrom = checkDateFrom;
	}
	public String getCheckDateTo() {
		return checkDateTo;
	}
	public void setCheckDateTo(String checkDateTo) {
		this.checkDateTo = checkDateTo;
	}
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
	public BigDecimal getMonthToDateCount() {
		return monthToDateCount;
	}
	public void setMonthToDateCount(BigDecimal monthToDateCount) {
		this.monthToDateCount = monthToDateCount;
	}
    

	
}
