package com.capspay.dto.eor;

public class FundsReceiveDto {
	
	String invoiceNumber;
	String amount;
	long invoiceGroupId;
	
	public String getInvoiceNumber() {
		return invoiceNumber;
	}
	public void setInvoiceNumber(String invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}
	public String getAmount() {
		return amount;
	}
	public void setAmount(String amount) {
		this.amount = amount;
	}
	public long getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

}
