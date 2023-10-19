package com.capspay.dto.gtn;

import java.math.BigDecimal;

public class TaxOverrideAmountDto {
		
	private Long invoiceGroupId;
	private Integer eorEmployeeId;
	private Long timecardHeaderId;
	private Integer tcTaxOverrideId;
	private Integer taxTypeId;
	private String taxType;
	private BigDecimal taxOverrideAmount;	
	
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
	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}
	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}
	public Integer getTcTaxOverrideId() {
		return tcTaxOverrideId;
	}
	public void setTcTaxOverrideId(Integer tcTaxOverrideId) {
		this.tcTaxOverrideId = tcTaxOverrideId;
	}
	public Integer getTaxTypeId() {
		return taxTypeId;
	}
	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}
	public String getTaxType() {
		return taxType;
	}
	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}
	public BigDecimal getTaxOverrideAmount() {
		return taxOverrideAmount;
	}
	public void setTaxOverrideAmount(BigDecimal taxOverrideAmount) {
		this.taxOverrideAmount = taxOverrideAmount;
	}	
}