package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.TreeMap;

public class PaycardDataDto implements Serializable {

	private static final long serialVersionUID = 2390565945301759265L;

	private BigDecimal periodGross = BigDecimal.ZERO;
	private BigDecimal period1XGross = BigDecimal.ZERO;
	private BigDecimal periodHours = BigDecimal.ZERO;
	private BigDecimal period1xHours = BigDecimal.ZERO;
	private BigDecimal periodTaxableGross = BigDecimal.ZERO;
	private BigDecimal periodPensionableGross = BigDecimal.ZERO;
	private BigDecimal periodScaleGross = BigDecimal.ZERO;
	private BigDecimal periodDays = BigDecimal.ZERO;
	private BigDecimal periodVac = BigDecimal.ZERO;
	private BigDecimal periodHol = BigDecimal.ZERO;
	private Long invoiceGroupId;
	private Integer eorEmployeeId;
	private BigDecimal amountCalculatedOn = BigDecimal.ZERO;
	public boolean isGTN = false;
	
	public TreeMap<String, DeductionDto> preTaxDeductions;
	public TreeMap<String, DeductionDto> postTaxDeductions;
	
	public BigDecimal getPeriodGross() {
		return periodGross;
	}

	public void setPeriodGross(BigDecimal periodGross) {
		this.periodGross = periodGross;
	}

	public BigDecimal getPeriod1XGross() {
		return period1XGross;
	}

	public void setPeriod1XGross(BigDecimal period1xGross) {
		period1XGross = period1xGross;
	}

	public BigDecimal getPeriodHours() {
		return periodHours;
	}

	public void setPeriodHours(BigDecimal periodHours) {
		this.periodHours = periodHours;
	}

	public BigDecimal getPeriod1xHours() {
		return period1xHours;
	}

	public void setPeriod1xHours(BigDecimal period1xHours) {
		this.period1xHours = period1xHours;
	}

	public BigDecimal getPeriodTaxableGross() {
		return periodTaxableGross;
	}

	public void setPeriodTaxableGross(BigDecimal periodTaxableGross) {
		this.periodTaxableGross = periodTaxableGross;
	}

	public BigDecimal getPeriodPensionableGross() {
		return periodPensionableGross;
	}

	public void setPeriodPensionableGross(BigDecimal periodPensionableGross) {
		this.periodPensionableGross = periodPensionableGross;
	}

	public BigDecimal getPeriodScaleGross() {
		return periodScaleGross;
	}

	public void setPeriodScaleGross(BigDecimal periodScaleGross) {
		this.periodScaleGross = periodScaleGross;
	}

	public BigDecimal getPeriodDays() {
		return periodDays;
	}

	public void setPeriodDays(BigDecimal periodDays) {
		this.periodDays = periodDays;
	}

	public BigDecimal getPeriodVac() {
		return periodVac;
	}

	public void setPeriodVac(BigDecimal periodVac) {
		this.periodVac = periodVac;
	}

	public BigDecimal getPeriodHol() {
		return periodHol;
	}

	public void setPeriodHol(BigDecimal periodHol) {
		this.periodHol = periodHol;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public BigDecimal getAmountCalculatedOn() {
		return amountCalculatedOn;
	}

	public void setAmountCalculatedOn(BigDecimal amountCalculatedOn) {
		this.amountCalculatedOn = amountCalculatedOn;
	}

	public boolean isGTN() {
		return isGTN;
	}

	public void setGTN(boolean isGTN) {
		this.isGTN = isGTN;
	}

	public TreeMap<String, DeductionDto> getPreTaxDeductions() {
		return preTaxDeductions;
	}

	public void setPreTaxDeductions(TreeMap<String, DeductionDto> preTaxDeductions) {
		this.preTaxDeductions = preTaxDeductions;
	}

	public TreeMap<String, DeductionDto> getPostTaxDeductions() {
		return postTaxDeductions;
	}

	public void setPostTaxDeductions(TreeMap<String, DeductionDto> postTaxDeductions) {
		this.postTaxDeductions = postTaxDeductions;
	}

	
}
