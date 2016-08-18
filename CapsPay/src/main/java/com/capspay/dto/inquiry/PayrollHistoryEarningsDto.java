package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class PayrollHistoryEarningsDto implements Serializable {

	private static final long serialVersionUID = 2413547467286992881L;

	private BigDecimal taxableWages;
	private BigDecimal nonTaxableWages;
	private BigDecimal wagesTotal;
	private Long paySheetId;
	/*private BigDecimal tips;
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
	private BigDecimal totalEarningWages;*/
	
	public BigDecimal getTaxableWages() {
		return taxableWages;
	}
	public void setTaxableWages(BigDecimal taxableWages) {
		this.taxableWages = taxableWages;
	}
	public BigDecimal getNonTaxableWages() {
		return nonTaxableWages;
	}
	public void setNonTaxableWages(BigDecimal nonTaxableWages) {
		this.nonTaxableWages = nonTaxableWages;
	}
	public BigDecimal getWagesTotal() {
		return wagesTotal;
	}
	public void setWagesTotal(BigDecimal wagesTotal) {
		this.wagesTotal = wagesTotal;
	}
	public Long getPaySheetId() {
		return paySheetId;
	}
	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}
	
}
