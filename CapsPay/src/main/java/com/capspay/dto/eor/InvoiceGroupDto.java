package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class InvoiceGroupDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = 4218069077723519220L;

	Long invoiceGroupId;
	Integer eorId;
	Integer clientId;
	Integer projectId;
	Integer officeId;
	Integer invoiceOfficeId;
	Integer wcGroupId;
	Date dueDate;
	String payDate;
	Integer payPeriodDaily;
	Integer payPeriodWeekly;
	Integer payPeriodBiWeekly;
	Integer payPeriodSemiMonthly;
	Integer payPeriodMonthly;
	Integer payPeriodQuarterly;
	Integer payPeriodSemiAnnually;
	Integer payPeriodAnnually;
	String status;
	boolean isGtnRan;
	boolean isError;
	boolean isFinalized;
	boolean isCheckReissue;
	boolean isCheckNumbersAssigned;
	boolean isChecksPrinted;
	boolean isDdCreated;
	boolean isSentToAccounting;
	boolean isOnHold;
	boolean isDeleted;
	Integer updateCount;
	Date createdOn;
	Date finalizedDate;
	Date updatedOn;
	Integer updatedBy;
	Integer bankId;
	Integer bankDdId;
	boolean isExecutivePay;
	boolean isPriorYearW2;
	boolean isAdjustedPreCloseW2;

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public Integer getInvoiceOfficeId() {
		return invoiceOfficeId;
	}

	public void setInvoiceOfficeId(Integer invoiceOfficeId) {
		this.invoiceOfficeId = invoiceOfficeId;
	}

	public Integer getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Integer wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public Date getDueDate() {
		return dueDate;
	}

	public void setDueDate(Date dueDate) {
		this.dueDate = dueDate;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public Integer getPayPeriodDaily() {
		return payPeriodDaily;
	}

	public void setPayPeriodDaily(Integer payPeriodDaily) {
		this.payPeriodDaily = payPeriodDaily;
	}

	public Integer getPayPeriodWeekly() {
		return payPeriodWeekly;
	}

	public void setPayPeriodWeekly(Integer payPeriodWeekly) {
		this.payPeriodWeekly = payPeriodWeekly;
	}

	public Integer getPayPeriodBiWeekly() {
		return payPeriodBiWeekly;
	}

	public void setPayPeriodBiWeekly(Integer payPeriodBiWeekly) {
		this.payPeriodBiWeekly = payPeriodBiWeekly;
	}

	public Integer getPayPeriodSemiMonthly() {
		return payPeriodSemiMonthly;
	}

	public void setPayPeriodSemiMonthly(Integer payPeriodSemiMonthly) {
		this.payPeriodSemiMonthly = payPeriodSemiMonthly;
	}

	public Integer getPayPeriodMonthly() {
		return payPeriodMonthly;
	}

	public void setPayPeriodMonthly(Integer payPeriodMonthly) {
		this.payPeriodMonthly = payPeriodMonthly;
	}

	public Integer getPayPeriodQuarterly() {
		return payPeriodQuarterly;
	}

	public void setPayPeriodQuarterly(Integer payPeriodQuarterly) {
		this.payPeriodQuarterly = payPeriodQuarterly;
	}

	public Integer getPayPeriodSemiAnnually() {
		return payPeriodSemiAnnually;
	}

	public void setPayPeriodSemiAnnually(Integer payPeriodSemiAnnually) {
		this.payPeriodSemiAnnually = payPeriodSemiAnnually;
	}

	public Integer getPayPeriodAnnually() {
		return payPeriodAnnually;
	}

	public void setPayPeriodAnnually(Integer payPeriodAnnually) {
		this.payPeriodAnnually = payPeriodAnnually;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public boolean isGtnRan() {
		return isGtnRan;
	}

	public void setGtnRan(boolean isGtnRan) {
		this.isGtnRan = isGtnRan;
	}

	public boolean isError() {
		return isError;
	}

	public void setError(boolean isError) {
		this.isError = isError;
	}

	public boolean isFinalized() {
		return isFinalized;
	}

	public void setFinalized(boolean isFinalized) {
		this.isFinalized = isFinalized;
	}

	public boolean isCheckReissue() {
		return isCheckReissue;
	}

	public void setCheckReissue(boolean isCheckReissue) {
		this.isCheckReissue = isCheckReissue;
	}

	public boolean isCheckNumbersAssigned() {
		return isCheckNumbersAssigned;
	}

	public void setCheckNumbersAssigned(boolean isCheckNumbersAssigned) {
		this.isCheckNumbersAssigned = isCheckNumbersAssigned;
	}

	public boolean isChecksPrinted() {
		return isChecksPrinted;
	}

	public void setChecksPrinted(boolean isChecksPrinted) {
		this.isChecksPrinted = isChecksPrinted;
	}

	public boolean isDdCreated() {
		return isDdCreated;
	}

	public void setDdCreated(boolean isDdCreated) {
		this.isDdCreated = isDdCreated;
	}

	public boolean isSentToAccounting() {
		return isSentToAccounting;
	}

	public void setSentToAccounting(boolean isSentToAccounting) {
		this.isSentToAccounting = isSentToAccounting;
	}

	public boolean isOnHold() {
		return isOnHold;
	}

	public void setOnHold(boolean isOnHold) {
		this.isOnHold = isOnHold;
	}

	public boolean isDeleted() {
		return isDeleted;
	}

	public void setDeleted(boolean isDeleted) {
		this.isDeleted = isDeleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public Date getFinalizedDate() {
		return finalizedDate;
	}

	public void setFinalizedDate(Date finalizedDate) {
		this.finalizedDate = finalizedDate;
	}

	public Date getUpdatedOn() {
		return updatedOn;
	}

	public void setUpdatedOn(Date updatedOn) {
		this.updatedOn = updatedOn;
	}

	public Integer getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}

	public Integer getBankId() {
		return bankId;
	}

	public void setBankId(Integer bankId) {
		this.bankId = bankId;
	}

	public Integer getBankDdId() {
		return bankDdId;
	}

	public void setBankDdId(Integer bankDdId) {
		this.bankDdId = bankDdId;
	}

	public boolean isExecutivePay() {
		return isExecutivePay;
	}

	public void setExecutivePay(boolean isExecutivePay) {
		this.isExecutivePay = isExecutivePay;
	}

	public boolean isPriorYearW2() {
		return isPriorYearW2;
	}

	public void setPriorYearW2(boolean isPriorYearW2) {
		this.isPriorYearW2 = isPriorYearW2;
	}

	public boolean isAdjustedPreCloseW2() {
		return isAdjustedPreCloseW2;
	}

	public void setAdjustedPreCloseW2(boolean isAdjustedPreCloseW2) {
		this.isAdjustedPreCloseW2 = isAdjustedPreCloseW2;
	}
}
