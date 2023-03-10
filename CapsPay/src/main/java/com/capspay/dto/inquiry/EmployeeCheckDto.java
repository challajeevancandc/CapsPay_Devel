package com.capspay.dto.inquiry;

import java.io.Serializable;

public class EmployeeCheckDto implements Serializable {

	private static final long serialVersionUID = -2686061902065777854L;

	private String checkNumber;
	private String bankNumber;
	private String checkDate;
	private String startDate;
	private String endDate;
	private String checkAmount;
	private String eftAmount;
	private String paid;
	private String paidDate;
	private String voided;
	private String voidDate;
	private String taxState;
	private String taxAmount;
	private String nontaxAmount;
	private String checkType;
	private String paymentType;
	private String postDate;
	private String eorId;
	private String eorEmployeeId;
	private String orderCols;

	private String checkDateAll;
	private String checkDateFrom;
	private String checkDateTo;
	private String taxYear;

	private String checks;
	private String quarter;
	private String w2adj;

	private String batchId;
	private String projectId;
	private String clientId;
	private String clientName;
	private String amCustomerNum;
	private String invoiceNumber;
	private Integer offsetRecordsCount;

	private String payeeSSN;
	private String payeeName;
	private String payeeCorp;
	private String stopDate;
	private String stopPaymentStatus;
	private String checkStatus;
	private String fileRefId;

	public String getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(String checkNumber) {
		this.checkNumber = checkNumber;
	}

	public String getBankNumber() {
		return bankNumber;
	}

	public void setBankNumber(String bankNumber) {
		this.bankNumber = bankNumber;
	}

	public String getCheckDate() {
		return checkDate;
	}

	public void setCheckDate(String checkDate) {
		this.checkDate = checkDate;
	}

	public String getStartDate() {
		return startDate;
	}

	public void setStartDate(String startDate) {
		this.startDate = startDate;
	}

	public String getEndDate() {
		return endDate;
	}

	public void setEndDate(String endDate) {
		this.endDate = endDate;
	}

	public String getCheckAmount() {
		return checkAmount;
	}

	public void setCheckAmount(String checkAmount) {
		this.checkAmount = checkAmount;
	}

	public String getEftAmount() {
		return eftAmount;
	}

	public void setEftAmount(String eftAmount) {
		this.eftAmount = eftAmount;
	}

	public String getPaid() {
		return paid;
	}

	public void setPaid(String paid) {
		this.paid = paid;
	}

	public String getPaidDate() {
		return paidDate;
	}

	public void setPaidDate(String paidDate) {
		this.paidDate = paidDate;
	}

	public String getVoided() {
		return voided;
	}

	public void setVoided(String voided) {
		this.voided = voided;
	}

	public String getVoidDate() {
		return voidDate;
	}

	public void setVoidDate(String voidDate) {
		this.voidDate = voidDate;
	}

	public String getTaxState() {
		return taxState;
	}

	public void setTaxState(String taxState) {
		this.taxState = taxState;
	}

	public String getTaxAmount() {
		return taxAmount;
	}

	public void setTaxAmount(String taxAmount) {
		this.taxAmount = taxAmount;
	}

	public String getNontaxAmount() {
		return nontaxAmount;
	}

	public void setNontaxAmount(String nontaxAmount) {
		this.nontaxAmount = nontaxAmount;
	}

	public String getCheckType() {
		return checkType;
	}

	public void setCheckType(String checkType) {
		this.checkType = checkType;
	}

	public String getPaymentType() {
		return paymentType;
	}

	public void setPaymentType(String paymentType) {
		this.paymentType = paymentType;
	}

	public String getPostDate() {
		return postDate;
	}

	public void setPostDate(String postDate) {
		this.postDate = postDate;
	}

	public String getEorId() {
		return eorId;
	}

	public void setEorId(String eorId) {
		this.eorId = eorId;
	}

	public String getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(String eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getOrderCols() {
		return orderCols;
	}

	public void setOrderCols(String orderCols) {
		this.orderCols = orderCols;
	}

	public String getCheckDateAll() {
		return checkDateAll;
	}

	public void setCheckDateAll(String checkDateAll) {
		this.checkDateAll = checkDateAll;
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

	public String getTaxYear() {
		return taxYear;
	}

	public void setTaxYear(String taxYear) {
		this.taxYear = taxYear;
	}

	public String getChecks() {
		return checks;
	}

	public void setChecks(String checks) {
		this.checks = checks;
	}

	public String getQuarter() {
		return quarter;
	}

	public void setQuarter(String quarter) {
		this.quarter = quarter;
	}

	public String getW2adj() {
		return w2adj;
	}

	public void setW2adj(String w2adj) {
		this.w2adj = w2adj;
	}

	public String getBatchId() {
		return batchId;
	}

	public void setBatchId(String batchId) {
		this.batchId = batchId;
	}

	public String getProjectId() {
		return projectId;
	}

	public void setProjectId(String projectId) {
		this.projectId = projectId;
	}

	public String getClientId() {
		return clientId;
	}

	public void setClientId(String clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getAmCustomerNum() {
		return amCustomerNum;
	}

	public void setAmCustomerNum(String amCustomerNum) {
		this.amCustomerNum = amCustomerNum;
	}

	public String getInvoiceNumber() {
		return invoiceNumber;
	}

	public void setInvoiceNumber(String invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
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

	public Integer getOffsetRecordsCount() {
		return offsetRecordsCount;
	}

	public void setOffsetRecordsCount(Integer offsetRecordsCount) {
		this.offsetRecordsCount = offsetRecordsCount;
	}

	public String getStopDate() {
		return stopDate;
	}

	public void setStopDate(String stopDate) {
		this.stopDate = stopDate;
	}

	public String getStopPaymentStatus() {
		return stopPaymentStatus;
	}

	public void setStopPaymentStatus(String stopPaymentStatus) {
		this.stopPaymentStatus = stopPaymentStatus;
	}

	public String getCheckStatus() {
		return checkStatus;
	}

	public void setCheckStatus(String checkStatus) {
		this.checkStatus = checkStatus;
	}

	public String getFileRefId() {
		return fileRefId;
	}

	public void setFileRefId(String fileRefId) {
		this.fileRefId = fileRefId;
	}

}