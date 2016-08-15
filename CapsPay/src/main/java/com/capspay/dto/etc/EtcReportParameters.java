package com.capspay.dto.etc;

import java.io.Serializable;

public class EtcReportParameters implements Serializable {

	private static final long serialVersionUID = 1L;

	private String eorId;
	private String invoiceGroupId;

	private String checkNumber;

	private String clientId;

	private String ProjectId;

	private String isCheckStub;

	private String userId;

	private String clientIds;

	private String projectIds;

	private String jobFrom;

	private String jobTo;

	private String batchFrom;

	private String batchTo;

	private String ssnFrom;

	private String ssnTo;

	private String invoiceDateFrom;

	private String invoiceDateTo;

	private String workDateFrom;

	private String workDateTo;

	private String checkDateFrom;

	private String checkDateTo;

	private String aggregateBy;

	private String invoiceNumberFrom;

	private String invoiceNumberTo;

	private String orderBy;

	public String getEorId() {
		return eorId;
	}

	public void setEorId(String eorId) {
		this.eorId = eorId;
	}

	public String getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(String invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(String checkNumber) {
		this.checkNumber = checkNumber;
	}

	public String getClientId() {
		return clientId;
	}

	public void setClientId(String clientId) {
		this.clientId = clientId;
	}

	public String getProjectId() {
		return ProjectId;
	}

	public void setProjectId(String projectId) {
		ProjectId = projectId;
	}

	public String getIsCheckStub() {
		return isCheckStub;
	}

	public void setIsCheckStub(String isCheckStub) {
		this.isCheckStub = isCheckStub;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getClientIds() {
		return clientIds;
	}

	public void setClientIds(String clientIds) {
		this.clientIds = clientIds;
	}

	public String getProjectIds() {
		return projectIds;
	}

	public void setProjectIds(String projectIds) {
		this.projectIds = projectIds;
	}

	public String getJobFrom() {
		return jobFrom;
	}

	public void setJobFrom(String jobFrom) {
		this.jobFrom = jobFrom;
	}

	public String getJobTo() {
		return jobTo;
	}

	public void setJobTo(String jobTo) {
		this.jobTo = jobTo;
	}

	public String getBatchFrom() {
		return batchFrom;
	}

	public void setBatchFrom(String batchFrom) {
		this.batchFrom = batchFrom;
	}

	public String getBatchTo() {
		return batchTo;
	}

	public void setBatchTo(String batchTo) {
		this.batchTo = batchTo;
	}

	public String getSsnFrom() {
		return ssnFrom;
	}

	public void setSsnFrom(String ssnFrom) {
		this.ssnFrom = ssnFrom;
	}

	public String getSsnTo() {
		return ssnTo;
	}

	public void setSsnTo(String ssnTo) {
		this.ssnTo = ssnTo;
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

	public String getWorkDateFrom() {
		return workDateFrom;
	}

	public void setWorkDateFrom(String workDateFrom) {
		this.workDateFrom = workDateFrom;
	}

	public String getWorkDateTo() {
		return workDateTo;
	}

	public void setWorkDateTo(String workDateTo) {
		this.workDateTo = workDateTo;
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

	public String getAggregateBy() {
		return aggregateBy;
	}

	public void setAggregateBy(String aggregateBy) {
		this.aggregateBy = aggregateBy;
	}

	public String getInvoiceNumberFrom() {
		return invoiceNumberFrom;
	}

	public void setInvoiceNumberFrom(String invoiceNumberFrom) {
		this.invoiceNumberFrom = invoiceNumberFrom;
	}

	public String getInvoiceNumberTo() {
		return invoiceNumberTo;
	}

	public void setInvoiceNumberTo(String invoiceNumberTo) {
		this.invoiceNumberTo = invoiceNumberTo;
	}

	public String getOrderBy() {
		return orderBy;
	}

	public void setOrderBy(String orderBy) {
		this.orderBy = orderBy;
	}

}
