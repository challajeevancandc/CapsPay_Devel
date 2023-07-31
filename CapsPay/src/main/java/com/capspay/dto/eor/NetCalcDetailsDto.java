package com.capspay.dto.eor;

import java.math.BigDecimal;

public class NetCalcDetailsDto {
	
	private Long invoiceGroupId;
	private Long batchId;
	private String paymentStatus;
	private String paymentType;
	private BigDecimal checkAmount;
	private BigDecimal depositAmount;
	private BigDecimal deductions;
	private BigDecimal netCheck;
	private BigDecimal netPsCalc;
	
	
	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	public String getPaymentStatus() {
		return paymentStatus;
	}
	public void setPaymentStatus(String paymentStatus) {
		this.paymentStatus = paymentStatus;
	}
	public String getPaymentType() {
		return paymentType;
	}
	public void setPaymentType(String paymentType) {
		this.paymentType = paymentType;
	}
	public BigDecimal getCheckAmount() {
		return checkAmount;
	}
	public void setCheckAmount(BigDecimal checkAmount) {
		this.checkAmount = checkAmount;
	}
	public BigDecimal getDepositAmount() {
		return depositAmount;
	}
	public void setDepositAmount(BigDecimal depositAmount) {
		this.depositAmount = depositAmount;
	}
	public BigDecimal getDeductions() {
		return deductions;
	}
	public void setDeductions(BigDecimal deductions) {
		this.deductions = deductions;
	}
	public BigDecimal getNetCheck() {
		return netCheck;
	}
	public void setNetCheck(BigDecimal netCheck) {
		this.netCheck = netCheck;
	}
	public BigDecimal getNetPsCalc() {
		return netPsCalc;
	}
	public void setNetPsCalc(BigDecimal netPsCalc) {
		this.netPsCalc = netPsCalc;
	}
	
		

}
