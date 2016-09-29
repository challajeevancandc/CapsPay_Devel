package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnReissuePaymentDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	Long invoiceGroupId;
	Integer eorEmployeeId;
	String ssn;
	String employeeName;
	Long paySheetId;
	int isPayExpenseSepCheck;
	BigDecimal totalNet;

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

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getEmployeeName() {
		return employeeName;
	}

	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public int getIsPayExpenseSepCheck() {
		return isPayExpenseSepCheck;
	}

	public void setIsPayExpenseSepCheck(int isPayExpenseSepCheck) {
		this.isPayExpenseSepCheck = isPayExpenseSepCheck;
	}

	public BigDecimal getTotalNet() {
		return totalNet;
	}

	public void setTotalNet(BigDecimal totalNet) {
		this.totalNet = totalNet;
	}

}
