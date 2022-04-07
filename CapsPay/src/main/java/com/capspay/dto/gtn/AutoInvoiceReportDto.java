package com.capspay.dto.gtn;

import java.io.Serializable;

public class AutoInvoiceReportDto implements Serializable{
	
	private String invoiceNumber;
	private Integer invoiceGroupId;
	private String batchId;
	private Integer isFinalized;
	private Integer isSentToAccounting;
	private Integer clientId;
	private Integer autoInvoiceReportGroupId;
	private Integer isInvoiceReportSent;
	private String amCustNum;
	private String reportName;
	private Integer eorId;
	private String otherInvoiceDelivery;
	private Integer updatedBy;
	
	
	public String getInvoiceNumber() {
		return invoiceNumber;
	}
	public void setInvoiceNumber(String invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}
	public Integer getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(Integer invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public String getBatchId() {
		return batchId;
	}
	public void setBatchId(String batchId) {
		this.batchId = batchId;
	}
	public Integer getIsFinalized() {
		return isFinalized;
	}
	public void setIsFinalized(Integer isFinalized) {
		this.isFinalized = isFinalized;
	}
	public Integer getIsSentToAccounting() {
		return isSentToAccounting;
	}
	public void setIsSentToAccounting(Integer isSentToAccounting) {
		this.isSentToAccounting = isSentToAccounting;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}
	public Integer getAutoInvoiceReportGroupId() {
		return autoInvoiceReportGroupId;
	}
	public void setAutoInvoiceReportGroupId(Integer autoInvoiceReportGroupId) {
		this.autoInvoiceReportGroupId = autoInvoiceReportGroupId;
	}
	public Integer getIsInvoiceReportSent() {
		return isInvoiceReportSent;
	}
	public void setIsInvoiceReportSent(Integer isInvoiceReportSent) {
		this.isInvoiceReportSent = isInvoiceReportSent;
	}
	public String getAmCustNum() {
		return amCustNum;
	}
	public void setAmCustNum(String amCustNum) {
		this.amCustNum = amCustNum;
	}
	public String getReportName() {
		return reportName;
	}
	public void setReportName(String reportName) {
		this.reportName = reportName;
	}
	public Integer getEorId() {
		return eorId;
	}
	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	public String getOtherInvoiceDelivery() {
		return otherInvoiceDelivery;
	}
	public void setOtherInvoiceDelivery(String otherInvoiceDelivery) {
		this.otherInvoiceDelivery = otherInvoiceDelivery;
	}
	public Integer getUpdatedBy() {
		return updatedBy;
	}
	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}
	
	
}
