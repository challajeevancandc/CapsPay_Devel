package com.capspay.dto.eor;

import java.math.BigDecimal;

public class FundsReceiveDto {
	
	private String invoiceNum;
	private BigDecimal amount;
	private long invoiceGroupId;
	private BigDecimal invoiceAmount;
	private Integer amtMatched;
	private Integer eorId;
	private Integer isFinalized;
	
	public String getInvoiceNum() {
		return invoiceNum;
	}
	public void setInvoiceNum(String invoiceNum) {
		this.invoiceNum = invoiceNum;
	}
	public BigDecimal getAmount() {
		return amount;
	}
	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}
	public long getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public BigDecimal getInvoiceAmount() {
		return invoiceAmount;
	}
	public void setInvoiceAmount(BigDecimal invoiceAmount) {
		this.invoiceAmount = invoiceAmount;
	}
	public Integer getAmtMatched() {
		return amtMatched;
	}
	public void setAmtMatched(Integer amtMatched) {
		this.amtMatched = amtMatched;
	}
	public Integer getEorId() {
		return eorId;
	}
	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	public Integer getIsFinalized() {
		return isFinalized;
	}
	public void setIsFinalized(Integer isFinalized) {
		this.isFinalized = isFinalized;
	}
}
