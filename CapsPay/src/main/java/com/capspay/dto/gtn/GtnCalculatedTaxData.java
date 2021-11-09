package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnCalculatedTaxData implements Serializable {

	private static final long serialVersionUID = -1111208994601646498L;

	private Long timecardHeaderId;
	private String taxId;
	private String taxGeoCode;
	private BigDecimal taxGrossWages = BigDecimal.ZERO;
	private BigDecimal taxGrossSubjectWages = BigDecimal.ZERO;
	private BigDecimal taxSubjectWages = BigDecimal.ZERO;
	private BigDecimal taxAmount = BigDecimal.ZERO;
	private String taxDescription;
	private String taxPayType;
	private BigDecimal taxPercentage = BigDecimal.ZERO;
	private String calcBy;
	private Integer taxTypeId;
	private int isHeadTax;
	private int isAllowOptOut;
	private BigDecimal wageBaseWeek = BigDecimal.ZERO;
	private Long invoiceGroupId;
	private Integer eorEmployeeId;
	private Integer isCourtesyTax;
	private Integer includeGTLIncomeInFIT;

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public String getTaxId() {
		return taxId;
	}

	public void setTaxId(String taxId) {
		this.taxId = taxId;
	}

	public String getTaxGeoCode() {
		return taxGeoCode;
	}

	public void setTaxGeoCode(String taxGeoCode) {
		this.taxGeoCode = taxGeoCode;
	}

	public BigDecimal getTaxGrossWages() {
		return taxGrossWages;
	}

	public void setTaxGrossWages(BigDecimal taxGrossWages) {
		this.taxGrossWages = taxGrossWages;
	}

	public BigDecimal getTaxGrossSubjectWages() {
		return taxGrossSubjectWages;
	}

	public void setTaxGrossSubjectWages(BigDecimal taxGrossSubjectWages) {
		this.taxGrossSubjectWages = taxGrossSubjectWages;
	}

	public BigDecimal getTaxSubjectWages() {
		return taxSubjectWages;
	}

	public void setTaxSubjectWages(BigDecimal taxSubjectWages) {
		this.taxSubjectWages = taxSubjectWages;
	}

	public BigDecimal getTaxAmount() {
		return taxAmount;
	}

	public void setTaxAmount(BigDecimal taxAmount) {
		this.taxAmount = taxAmount;
	}

	public String getTaxDescription() {
		return taxDescription;
	}

	public void setTaxDescription(String taxDescription) {
		this.taxDescription = taxDescription;
	}

	public String getTaxPayType() {
		return taxPayType;
	}

	public void setTaxPayType(String taxPayType) {
		this.taxPayType = taxPayType;
	}

	public BigDecimal getTaxPercentage() {
		return taxPercentage;
	}

	public void setTaxPercentage(BigDecimal taxPercentage) {
		this.taxPercentage = taxPercentage;
	}

	public String getCalcBy() {
		return calcBy;
	}

	public void setCalcBy(String calcBy) {
		this.calcBy = calcBy;
	}

	public int getIsHeadTax() {
		return isHeadTax;
	}

	public void setIsHeadTax(int isHeadTax) {
		this.isHeadTax = isHeadTax;
	}

	public int getIsAllowOptOut() {
		return isAllowOptOut;
	}

	public void setIsAllowOptOut(int isAllowOptOut) {
		this.isAllowOptOut = isAllowOptOut;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public BigDecimal getWageBaseWeek() {
		return wageBaseWeek;
	}

	public void setWageBaseWeek(BigDecimal wageBaseWeek) {
		this.wageBaseWeek = wageBaseWeek;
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

	public Integer getIsCourtesyTax() {
		return isCourtesyTax;
	}

	public void setIsCourtesyTax(Integer isCourtesyTax) {
		this.isCourtesyTax = isCourtesyTax;
	}

	public Integer getIncludeGTLIncomeInFIT() {
		return includeGTLIncomeInFIT;
	}

	public void setIncludeGTLIncomeInFIT(Integer includeGTLIncomeInFIT) {
		this.includeGTLIncomeInFIT = includeGTLIncomeInFIT;
	}

}
