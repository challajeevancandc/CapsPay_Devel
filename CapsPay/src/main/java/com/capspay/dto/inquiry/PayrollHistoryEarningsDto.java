package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class PayrollHistoryEarningsDto implements Serializable {

	private static final long serialVersionUID = 2413547467286992881L;

	private BigDecimal regularHours;
	private BigDecimal regularWages;
	private BigDecimal overtimeHours;
	private BigDecimal overtimeWages;
	private BigDecimal holidayHours;
	private BigDecimal holidayWages;
	private BigDecimal vacationHours;
	private BigDecimal vacationWages;
	private BigDecimal personalHours;
	private BigDecimal personalWages;
	private BigDecimal sickHours;
	private BigDecimal sickWages;
	private BigDecimal earningHours;
	private BigDecimal earningWages;
	private BigDecimal otherTaxableWages;
	private BigDecimal otherNonTaxableWages;
	private BigDecimal tips;
	private BigDecimal prepaid;
	private BigDecimal totalWages;
	private BigDecimal totalDeductions;
	private BigDecimal federalTax;
	private BigDecimal stateTax;
	private BigDecimal localTax;
	private BigDecimal netAmount;
	private Long paySheetId;
	private Integer eorEmployeeId;
	private String payeeSSN;
	private String payeeName;
	private String payeeCorp;
	private BigDecimal wagesTotal;
	private BigDecimal hoursTotal;
	private BigDecimal totalEarningHours;
	private BigDecimal totalEarningWages;
	
	
	public BigDecimal getRegularHours() {
		return regularHours;
	}

	public void setRegularHours(BigDecimal regularHours) {
		this.regularHours = regularHours;
	}

	public BigDecimal getRegularWages() {
		return regularWages;
	}

	public void setRegularWages(BigDecimal regularWages) {
		this.regularWages = regularWages;
	}

	public BigDecimal getOvertimeHours() {
		return overtimeHours;
	}

	public void setOvertimeHours(BigDecimal overtimeHours) {
		this.overtimeHours = overtimeHours;
	}

	public BigDecimal getOvertimeWages() {
		return overtimeWages;
	}

	public void setOvertimeWages(BigDecimal overtimeWages) {
		this.overtimeWages = overtimeWages;
	}

	public BigDecimal getHolidayHours() {
		return holidayHours;
	}

	public void setHolidayHours(BigDecimal holidayHours) {
		this.holidayHours = holidayHours;
	}

	public BigDecimal getHolidayWages() {
		return holidayWages;
	}

	public void setHolidayWages(BigDecimal holidayWages) {
		this.holidayWages = holidayWages;
	}

	public BigDecimal getVacationHours() {
		return vacationHours;
	}

	public void setVacationHours(BigDecimal vacationHours) {
		this.vacationHours = vacationHours;
	}

	public BigDecimal getVacationWages() {
		return vacationWages;
	}

	public void setVacationWages(BigDecimal vacationWages) {
		this.vacationWages = vacationWages;
	}

	public BigDecimal getPersonalHours() {
		return personalHours;
	}

	public void setPersonalHours(BigDecimal personalHours) {
		this.personalHours = personalHours;
	}

	public BigDecimal getPersonalWages() {
		return personalWages;
	}

	public void setPersonalWages(BigDecimal personalWages) {
		this.personalWages = personalWages;
	}

	public BigDecimal getSickHours() {
		return sickHours;
	}

	public void setSickHours(BigDecimal sickHours) {
		this.sickHours = sickHours;
	}

	public BigDecimal getSickWages() {
		return sickWages;
	}

	public void setSickWages(BigDecimal sickWages) {
		this.sickWages = sickWages;
	}

	public BigDecimal getEarningHours() {
		return earningHours;
	}

	public void setEarningHours(BigDecimal earningHours) {
		this.earningHours = earningHours;
	}

	public BigDecimal getEarningWages() {
		return earningWages;
	}

	public void setEarningWages(BigDecimal earningWages) {
		this.earningWages = earningWages;
	}

	public BigDecimal getOtherTaxableWages() {
		return otherTaxableWages;
	}

	public void setOtherTaxableWages(BigDecimal otherTaxableWages) {
		this.otherTaxableWages = otherTaxableWages;
	}

	public BigDecimal getOtherNonTaxableWages() {
		return otherNonTaxableWages;
	}

	public void setOtherNonTaxableWages(BigDecimal otherNonTaxableWages) {
		this.otherNonTaxableWages = otherNonTaxableWages;
	}

	public BigDecimal getTips() {
		return tips;
	}

	public void setTips(BigDecimal tips) {
		this.tips = tips;
	}

	public BigDecimal getPrepaid() {
		return prepaid;
	}

	public void setPrepaid(BigDecimal prepaid) {
		this.prepaid = prepaid;
	}

	public BigDecimal getTotalWages() {
		return totalWages;
	}

	public void setTotalWages(BigDecimal totalWages) {
		this.totalWages = totalWages;
	}

	public BigDecimal getTotalDeductions() {
		return totalDeductions;
	}

	public void setTotalDeductions(BigDecimal totalDeductions) {
		this.totalDeductions = totalDeductions;
	}

	public BigDecimal getFederalTax() {
		return federalTax;
	}

	public void setFederalTax(BigDecimal federalTax) {
		this.federalTax = federalTax;
	}

	public BigDecimal getStateTax() {
		return stateTax;
	}

	public void setStateTax(BigDecimal stateTax) {
		this.stateTax = stateTax;
	}

	public BigDecimal getLocalTax() {
		return localTax;
	}

	public void setLocalTax(BigDecimal localTax) {
		this.localTax = localTax;
	}

	public BigDecimal getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getPayeeSSN() {
		return payeeSSN;
	}

	public void setPayeeSSN(String payeeSSN) {
		this.payeeSSN = payeeSSN;
	}

	public String getPayeeName() {
		return payeeName;
	}

	public void setPayeeName(String payeeName) {
		this.payeeName = payeeName;
	}

	public String getPayeeCorp() {
		return payeeCorp;
	}

	public void setPayeeCorp(String payeeCorp) {
		this.payeeCorp = payeeCorp;
	}

	public BigDecimal getWagesTotal() {
		return wagesTotal;
	}

	public void setWagesTotal(BigDecimal wagesTotal) {
		this.wagesTotal = wagesTotal;
	}

	public BigDecimal getHoursTotal() {
		return hoursTotal;
	}

	public void setHoursTotal(BigDecimal hoursTotal) {
		this.hoursTotal = hoursTotal;
	}

	public BigDecimal getTotalEarningHours() {
		return totalEarningHours;
	}

	public void setTotalEarningHours(BigDecimal totalEarningHours) {
		this.totalEarningHours = totalEarningHours;
	}

	public BigDecimal getTotalEarningWages() {
		return totalEarningWages;
	}

	public void setTotalEarningWages(BigDecimal totalEarningWages) {
		this.totalEarningWages = totalEarningWages;
	}

}
