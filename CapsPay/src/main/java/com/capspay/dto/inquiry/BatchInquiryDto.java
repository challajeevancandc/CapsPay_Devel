package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class BatchInquiryDto implements Serializable {

	private static final long serialVersionUID = 5208969017167321198L;

	private Integer invoiceGroupId;
	private Integer invoiceId;
	private Integer payCardGrossId;
	private Integer clientId;
	private String contractId;
	private Integer projectId;
	private String projectName;
	private Long batchId;
	private String firstWorkDate;
	private String lastWorkDate;
	private String clientName;
	private String payAmount;
	private String payRate;
	private String contractType;
	private String invoiceNumber;
	private String payDate;
	private String customerNumber;
	private Integer officeId;
	private String allInvoice;
	private String allTrans;
	private String allDue;
	private BigDecimal prTotal;
	private BigDecimal invoiceTotal;
	private String dueDate;
	private String taxableWages;
	private String nonTaxableWages;
	private String corporateWages;
	private String invoiceDateFrom;
	private String invoiceDateTo;
	private String transDateFrom;
	private String transDateTo;
	private String dueDateFrom;
	private String dueDateTo;
	private String batchStatus;
	private String batchCreatedDate;
	private Integer isAdjustment;
	private Integer isCheckNumbersAssigned;
	private String detailType;

	private Integer offsetRecordsCount;
	private String jobProduct;
	private String signatory;
	private Integer timecardCount;

	public Integer getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Integer invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(Integer invoiceId) {
		this.invoiceId = invoiceId;
	}

	public Integer getPayCardGrossId() {
		return payCardGrossId;
	}

	public void setPayCardGrossId(Integer payCardGrossId) {
		this.payCardGrossId = payCardGrossId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getContractId() {
		return contractId;
	}

	public void setContractId(String contractId) {
		this.contractId = contractId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getFirstWorkDate() {
		return firstWorkDate;
	}

	public void setFirstWorkDate(String firstWorkDate) {
		this.firstWorkDate = firstWorkDate;
	}

	public String getLastWorkDate() {
		return lastWorkDate;
	}

	public void setLastWorkDate(String lastWorkDate) {
		this.lastWorkDate = lastWorkDate;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getPayAmount() {
		return payAmount;
	}

	public void setPayAmount(String payAmount) {
		this.payAmount = payAmount;
	}

	public String getPayRate() {
		return payRate;
	}

	public void setPayRate(String payRate) {
		this.payRate = payRate;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public String getInvoiceNumber() {
		return invoiceNumber;
	}

	public void setInvoiceNumber(String invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public String getCustomerNumber() {
		return customerNumber;
	}

	public void setCustomerNumber(String customerNumber) {
		this.customerNumber = customerNumber;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public String getAllInvoice() {
		return allInvoice;
	}

	public void setAllInvoice(String allInvoice) {
		this.allInvoice = allInvoice;
	}

	public String getAllTrans() {
		return allTrans;
	}

	public void setAllTrans(String allTrans) {
		this.allTrans = allTrans;
	}

	public String getAllDue() {
		return allDue;
	}

	public void setAllDue(String allDue) {
		this.allDue = allDue;
	}

	public BigDecimal getPrTotal() {
		return prTotal;
	}

	public void setPrTotal(BigDecimal prTotal) {
		this.prTotal = prTotal;
	}

	public BigDecimal getInvoiceTotal() {
		return invoiceTotal;
	}

	public void setInvoiceTotal(BigDecimal invoiceTotal) {
		this.invoiceTotal = invoiceTotal;
	}

	public String getDueDate() {
		return dueDate;
	}

	public void setDueDate(String dueDate) {
		this.dueDate = dueDate;
	}

	public String getTaxableWages() {
		return taxableWages;
	}

	public void setTaxableWages(String taxableWages) {
		this.taxableWages = taxableWages;
	}

	public String getNonTaxableWages() {
		return nonTaxableWages;
	}

	public void setNonTaxableWages(String nonTaxableWages) {
		this.nonTaxableWages = nonTaxableWages;
	}

	public String getCorporateWages() {
		return corporateWages;
	}

	public void setCorporateWages(String corporateWages) {
		this.corporateWages = corporateWages;
	}

	public String getInvoiceDateFrom() {
		return invoiceDateFrom;
	}

	public void setInvoiceDateFrom(String invoiceDateFrom) {
		this.invoiceDateFrom = invoiceDateFrom;
	}

	public String getInvoiceDateTo() {
		return invoiceDateTo;
	}

	public void setInvoiceDateTo(String invoiceDateTo) {
		this.invoiceDateTo = invoiceDateTo;
	}

	public String getTransDateFrom() {
		return transDateFrom;
	}

	public void setTransDateFrom(String transDateFrom) {
		this.transDateFrom = transDateFrom;
	}

	public String getTransDateTo() {
		return transDateTo;
	}

	public void setTransDateTo(String transDateTo) {
		this.transDateTo = transDateTo;
	}

	public String getDueDateFrom() {
		return dueDateFrom;
	}

	public void setDueDateFrom(String dueDateFrom) {
		this.dueDateFrom = dueDateFrom;
	}

	public String getDueDateTo() {
		return dueDateTo;
	}

	public void setDueDateTo(String dueDateTo) {
		this.dueDateTo = dueDateTo;
	}

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public String getBatchCreatedDate() {
		return batchCreatedDate;
	}

	public void setBatchCreatedDate(String batchCreatedDate) {
		this.batchCreatedDate = batchCreatedDate;
	}

	public Integer getIsAdjustment() {
		return isAdjustment;
	}

	public void setIsAdjustment(Integer isAdjustment) {
		this.isAdjustment = isAdjustment;
	}

	public Integer getIsCheckNumbersAssigned() {
		return isCheckNumbersAssigned;
	}

	public void setIsCheckNumbersAssigned(Integer isCheckNumbersAssigned) {
		this.isCheckNumbersAssigned = isCheckNumbersAssigned;
	}

	public String getDetailType() {
		return detailType;
	}

	public void setDetailType(String detailType) {
		this.detailType = detailType;
	}

	public Integer getOffsetRecordsCount() {
		return offsetRecordsCount;
	}

	public void setOffsetRecordsCount(Integer offsetRecordsCount) {
		this.offsetRecordsCount = offsetRecordsCount;
	}

	public String getJobProduct() {
		return jobProduct;
	}

	public void setJobProduct(String jobProduct) {
		this.jobProduct = jobProduct;
	}

	public String getSignatory() {
		return signatory;
	}

	public void setSignatory(String signatory) {
		this.signatory = signatory;
	}

	public Integer getTimecardCount() {
		return timecardCount;
	}

	public void setTimecardCount(Integer timecardCount) {
		this.timecardCount = timecardCount;
	}
	
}
